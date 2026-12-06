# Third-party add-ons

Every folder under `addons/` comes from outside this project. Each is kept at a pinned version and isn't edited here; to change one, replace it with a new pinned release and update this file.

| Folder | What it is | Version | Source | License |
|---|---|---|---|---|
| `gut/` | GUT, the test framework | 9.7.1 | https://github.com/bitwes/Gut | MIT |
| `godot_ai/` | Godot AI editor add-on (development only; its game helper is stripped from exported builds) | 4.5.0 | https://github.com/godot-ai | see its folder |
| `NativeCameraPlugin/` | Native Camera: live camera frames on Android | 3.0 | https://github.com/godot-mobile-plugins/godot-native-camera/releases/tag/v3.0 | MIT |
| `QRPlugin/` | godot-qr: reads and makes QR codes on Android (Google ML Kit, ZXing) | 1.2 | https://github.com/godot-mobile-plugins/godot-qr/releases/tag/v1.2 | MIT |
| `GMPShared/` | Helper classes shared by the two plugins above (both ship it) | with them | as above | MIT |

## Checksums of the two Android plugins (step S, 2026-12-05)

Downloaded release files, checked against the SHA-256 GitHub publishes for each release asset:

| File | Bytes | SHA-256 |
|---|---|---|
| `NativeCameraPlugin-Android-v3.0.zip` | 50,299 | `03e13fffcf49c41c6e2a70d9ee6d15b9db33d076a791ea2bbc8233251c7ad4d5` |
| `QRPlugin-Android-v1.2.zip` | 27,212 | `4cf39e54269371f52f636a38dff0352e05260226821d181020521b789f0eaf81` |

The Android libraries copied from them, as committed:

| File | SHA-256 |
|---|---|
| `NativeCameraPlugin/bin/debug/NativeCameraPlugin-debug.aar` | `bbb3003ae4ac4ead3e45be56007c2b50907640bfc917436b1b47beb948f5bd35` |
| `NativeCameraPlugin/bin/release/NativeCameraPlugin-release.aar` | `3ca3f2c014624a33f1c44c6cf04676aec66e4719c9432f43650e80d2dfb7e898` |
| `QRPlugin/bin/debug/QRPlugin-debug.aar` | `48bafc6f387b1e2a35152cc3dd84b7145c66bffee7e16b2d7c3543df5bb2101c` |
| `QRPlugin/bin/release/QRPlugin-release.aar` | `f71bb986e1916f709a1e18d1a49ab365206b3e9a6854d0a87a22ea86f666aeb7` |

Notes:
- The two plugins ship `GMPShared/` with one difference: `GmpLogger.gd` names a different plugin in its log prefix. The QR plugin's copy is kept.
- godot-qr 1.2's `ScanError.get_code()` raises a script error on Android (the code arrives as a Java object). Read failures by description until this is fixed upstream.
- At Gradle build time the QR plugin also pulls `com.google.android.gms:play-services-mlkit-barcode-scanning:18.3.1`, `com.google.zxing:core:3.5.4` and `androidx.appcompat:appcompat:1.7.1`; the camera plugin pulls `androidx.appcompat:appcompat:1.7.1`.
