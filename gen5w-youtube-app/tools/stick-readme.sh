#!/bin/sh
# Write the stick's README.txt (called by build.sh).
#   sh tools/stick-readme.sh <out> <mod id> <version> <package name> <sha256> <mod uuid> [--test-notes <file>]
# With --test-notes, that file's text follows it (a test round's checklist). Every line stays at
# 78 characters or fewer, so the sheet prints.
set -e
OUT=$1; ID=$2; VERSION=$3; PKG=$4; SHA=$5; UUID=$6
NOTES=
[ "${7:-}" = "--test-notes" ] && NOTES=${8:?--test-notes needs a file}
if [ -n "$NOTES" ]; then
    [ -f "$NOTES" ] || { echo "stick-readme: no such file: $NOTES" >&2; exit 1; }
    if awk 'length > 78 { bad = 1 } END { exit !bad }' "$NOTES"; then
        echo "stick-readme: $NOTES has lines over 78 characters" >&2; exit 1
    fi
fi

cat > "$OUT" <<EOF
YouParked ($ID $VERSION) - HMG-API mod
======================================
YouTube on the head unit while parked. Private build, based on DeFlight's
Gen5W YouTube App (MIT). Not affiliated with YouTube or Google.

Package: HMGAPI/updates/$PKG.zip  (do not unzip it)
SHA-256: $SHA
Author key (Mod UUID): $UUID

BEFORE YOU START
- Needs HMG-API 1.1.0 or newer.
- Parked only. When the car leaves P, YouParked closes itself and the sound
  stops, even when it is behind another screen. It won't open again until
  the car is back in P.
- Internet comes from the phone's hotspot, with the phone's own Wi-Fi off.
  The head unit joins it through NEMESIS Manager > WiFi, as with ParkPlays.
- The package is large (about 65 MB): the web engine is inside it.

INSTALL
1. Copy BOTH folders, HMGAPI and YouParked, to the top level of a USB stick
   (FAT32 or exFAT). The empty YouParked folder receives the log.
2. Plug it in, open the HMG-API app, check for USB updates, and install
   "YouParked". Confirm the author key if asked (the Mod UUID above).
3. If the app asks to apply changes or to restart, do so.
4. A "YouParked" tile appears in the all-apps menu.

USE
- Open YouParked and sign in to YouTube.
- X (right end of the bar) closes the app and stops the sound. On Wi-Fi it
  first asks "Bring wireless Android Auto back?": Reconnect runs Bounce
  Connection if it is installed, else Restart in HMG-API opens HMG-API,
  where Restart unit brings it back. Just exit only closes.
- Closing YouParked (X, or leaving P) leaves the car silent: the radio or
  phone music does not come back by itself. Pick a source to hear it.
- Leaving YouParked for another screen (charging, map) keeps the sound
  going while parked, but only with YouTube Premium; without Premium,
  YouTube stops it.

PROBLEMS
The log is YouParked/youparked-log.txt on the stick (leave the stick in
for 10 seconds after closing the app). It records what the app does, not
the videos you watch.

REMOVE
HMG-API app > Mods > YouParked > Uninstall.
EOF
if [ -n "$NOTES" ]; then
    printf '\n' >> "$OUT"
    cat "$NOTES" >> "$OUT"
fi
if awk 'length > 78 { bad = 1 } END { exit !bad }' "$OUT"; then
    echo "stick-readme: a line in the README is over 78 characters" >&2; exit 1
fi
