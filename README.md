# YouParked

YouTube on the Kia/Hyundai Gen5W head unit while parked, as an [HMG-API](https://github.com/Open-HMG/HMG-API) mod.
Based on [DeFlight/gen5w-youtube-app](https://github.com/DeFlight/gen5w-youtube-app) (MIT), which is a NEMESIS
package; this fork packages it for HMG-API and adds the changes below.

Unofficial; not affiliated with YouTube, Google, Kia or Hyundai. Use it at your own risk.

## What it does

- **Parked only.** When the car leaves P, YouParked closes itself and the sound stops, even when it is behind another
  screen. It won't open again until the car is back in P.
- **X closes it.** X (right end of the bar) closes the app and stops the sound; nothing keeps playing in the
  background. Closing it leaves the car silent: pick a source to hear the radio or phone again.
- **Wireless Android Auto prompt.** On Wi-Fi, X first asks "Bring wireless Android Auto back?": Reconnect runs
  [Bounce Connection](https://github.com/lemoyneiv/hmgapi-bounce) if it is installed, else Restart in HMG-API opens
  HMG-API, where Restart unit brings it back. Just exit only closes.
- Leaving YouParked for another screen while parked keeps the sound going, but only with YouTube Premium; without
  Premium, YouTube stops it.

Internet comes from the phone's hotspot (phone Wi-Fi off), joined through NEMESIS Manager > WiFi.

The car's built-in mobile data is never used (from DeFlight's 1.0.1): while that is the head unit's only
connection, the video pauses, the page shows "No Wi-Fi or phone connection" and nothing goes out; it reloads by itself
when Wi-Fi or the phone is back.

## Install

Needs HMG-API 1.1.0 or newer. From the release, take `youparked-<version>.zip`:

1. On a USB stick (FAT32 or exFAT), put the zip at `HMGAPI/updates/youparked-<version>.zip` (do not unzip it), and
   make an empty folder `YouParked` at the top level: it receives the log.
2. Plug it in, open the HMG-API app, check for USB updates and install "YouParked". Confirm the author key if asked.
3. If the app asks to apply changes or to restart, do so. A "YouParked" tile appears in the all-apps menu.

Remove: HMG-API app > Mods > YouParked > Uninstall.

The log is `YouParked/youparked-log.txt` on the stick (leave the stick in for 10 seconds after closing the app). It
records what the app does, not the videos you watch.

## Build

The app is in `gen5w-youtube-app/`. Release builds are signed with the author's key, which is not in this repository;
`tools/build.sh` needs the HMG-API SDK, an author key and a keystore (`tools/local.env.example`). After merging
upstream changes, run `tools/check-patches.sh`: it fails if an upstream change undid one of this fork's patches.

## License

MIT (`LICENSE`): DeFlight's original work and this fork's changes. Third-party components: `THIRD-PARTY-NOTICES.md`.
