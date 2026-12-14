#!/bin/sh
# Check that YouParked's patches are in place. Run from gen5w-youtube-app/ after every
# `git merge upstream/main`: an upstream change can quietly bring back background playback or
# NEMESIS paths. Prints "ok <check>" or "FAIL <check>" per check, then OK or FAILED <n>.
cd "$(dirname "$0")/.." || exit 1
P=app/java/com/deflight/yt/app/Player.java
fail=0
ok() { echo "ok   $1"; }
bad() { echo "FAIL $1"; fail=$((fail + 1)); }
# the body of a method: from the line holding $1 to the next line that is exactly "    }" (CR ignored)
body() { tr -d '\r' < "$P" | awk -v s="$1" 'index($0, s) { on = 1 } on { print } on && $0 == "    }" { exit }'; }

if grep -q moveTaskToBack "$P"; then bad "no moveTaskToBack (X and driving never send playback to the back)"; else ok "no moveTaskToBack"; fi
if grep -rq /data/nemesis app/; then bad "no /data/nemesis paths in app/"; else ok "no /data/nemesis paths"; fi

B=$(body "void setDriving(boolean d)")
if [ -n "$B" ] && printf '%s\n' "$B" | grep -q 'finish();'; then ok "setDriving closes the app"; else bad "setDriving closes the app (finish)"; fi

B=$(body "void close()")
if [ -n "$B" ] && printf '%s\n' "$B" | grep -q 'finish();' && ! printf '%s\n' "$B" | grep -q 'if ('; then
    ok "close() always finishes"; else bad "close() always finishes"; fi
if printf '%s\n' "$B" | grep -q 'ExitFlow.exit('; then ok "close() asks about wireless Android Auto on Wi-Fi"; else bad "close() goes through ExitFlow.exit (ParkPlays' Wi-Fi / Bounce prompt)"; fi

B=$(body "protected void onPause()")
if printf '%s\n' "$B" | grep -q 'playing && carAudio'; then ok "onPause keeps the poll while playing"; else bad "onPause keeps the poll while playing (driving check behind other screens)"; fi

# a video that starts after the app left the screen (buffering, autoplay, ad handover) must restart the
# driving poll: onPause stops it when nothing was playing at that moment
B=$(tr -d '\r' < "$P" | awk 'index($0, "void onPlay(GeckoSession") { on = 1 } on { print } on && /}[ \t]*$/ { exit }')
if printf '%s\n' "$B" | grep -q 'h.post(poll)'; then ok "onPlay restarts the driving poll"; else bad "onPlay restarts the driving poll (sound that starts behind another screen)"; fi

# leaving (X or driving) keeps audio focus, so the car stays silent instead of going back to the previous
# source (car test 2026-12-08: Bluetooth music came on after the driving close)
B=$(body "protected void onDestroy()")
if [ -n "$B" ] && ! printf '%s\n' "$B" | grep -q 'giveCarAudio()'; then ok "leaving keeps audio focus (silence)"; else bad "onDestroy must not give the car's audio back (silence after leaving)"; fi
# one focus listener for every Player instance: a reopened YouParked asks again with the same listener, so it
# never takes focus from itself, and a loss pauses the CURRENT screen's video
if tr -d '\r' < "$P" | grep -q 'static final android.media.AudioManager.OnAudioFocusChangeListener focusListener'; then
    ok "one shared audio focus listener"; else bad "focusListener is static (shared across Player instances)"; fi

if tr -d '\r' < app/build.gradle | grep -q "applicationId 'dev.amc2002.youparked'"; then ok "applicationId"; else bad "applicationId dev.amc2002.youparked"; fi
if grep -q '<string name="app_name">YouParked</string>' app/res/values/strings.xml; then ok "app_name"; else bad "app_name YouParked"; fi

PY=python3; $PY -c "import sys" 2>/dev/null || PY=python
M=mod/youparked/mod.json
if [ -f "$M" ] && $PY -c "import json,sys; m=json.load(open(sys.argv[1])); sys.exit(0 if 'dev.amc2002.youparked' in m.get('not_while_driving', []) else 1)" "$M" 2>/dev/null; then
    ok "mod.json not_while_driving"; else bad "mod.json parses and not_while_driving names dev.amc2002.youparked"; fi

# HMG-API expands a launcher class starting with "." with the PACKAGE (Mods.java), but the activity lives in
# upstream's namespace com.deflight.yt.app, so the tile must name it in full
if [ -f "$M" ] && $PY -c "import json,sys; m=json.load(open(sys.argv[1])); sys.exit(0 if all(e['class'] == 'com.deflight.yt.app.Player' for e in m['provides']['launcher']) else 1)" "$M" 2>/dev/null; then
    ok "launcher class com.deflight.yt.app.Player"; else bad "launcher class is com.deflight.yt.app.Player (not .Player: HMG-API prefixes the package)"; fi

if [ $fail -eq 0 ]; then echo OK; exit 0; fi
echo "FAILED $fail"; exit 1
