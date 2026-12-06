# Phone scanner check

Proves a phone can read a QR code shown on the table's screen, live from its rear camera, with the pinned camera and QR plugins (see `addons/THIRD_PARTY.md`). The app shows the camera preview and every text it reads; each read is also logged as `SCANNER CHECK: read "..."`.

**Last passed:** 2026-12-05 on a Google Pixel Fold (Android 17 / API 37, arm64-v8a, Google Play services 26.46): about three reads a second once the code was in view.

## What you need
- An Android phone with Google Play services (the QR reader is Google ML Kit), Developer options on, and USB debugging on; connect it by USB and tap "Allow" when it asks to trust the computer.
- Godot 4.7.2 with its export templates installed (Editor → Manage Export Templates).
- JDK 17, set as Editor Settings → Export → Android → Java SDK Path.
- The Android SDK, set as Editor Settings → Export → Android → Android SDK Path (Godot's docs list Build-Tools 35.0.1, Platform 35, NDK r28b; the check passed with Build-Tools 35.0.0/36.1, Platform 36 and NDK 28.2, which Gradle accepted).
- The Android build template installed in `android/build/` (Project → Install Android Build Template). It is git-ignored.

## Build, install and run (Windows, Git Bash)
1. **Work around the `;` in the project folder's name.** Java treats `;` as a separator, so Gradle can't start from this folder. Build through a link whose path has no `;` (PowerShell):
   `New-Item -ItemType Junction -Path C:\react_project -Target "<the project folder>"`
2. **Turn Gradle's background daemon off for the export.** Otherwise the headless export hangs after the build succeeds:
   `export GRADLE_OPTS="-Dorg.gradle.daemon=false"`
3. **Export** (about a minute; the first build downloads Gradle and the libraries):
   `"<Godot console exe>" --headless --path C:/react_project --export-debug "Android scanner check" build/scanner_check.apk`
4. **Install and start:**
   `adb install -r build/scanner_check.apk`
   `adb shell am start -n org.reactartsofwar.scannercheck/com.godot.game.GodotAppLauncher`
5. **Watch the reads** while pointing the phone at any QR code (for example one on the computer screen):
   `adb logcat -v time | grep "SCANNER CHECK"`
6. Allow the camera when asked. Expected: `camera started`, `first frame: 1280 x 720`, then `read "..."` lines; a frame without a code logs `scan failed: No QR code detected` once.

To remove the app afterwards: `adb uninstall org.reactartsofwar.scannercheck`.
