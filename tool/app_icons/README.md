# Event app icons — generating and adding icons

Seasonal launcher icons are bundled in the app and switched at runtime by Remote Config
(see `documents/v6.0.34/alpha/v6.0.34 - Dynamic App Icon - Firebase Setup.md`). This
folder holds the source artwork and the script that turns one square image into every
Android and iOS icon file.

## Requirements

- macOS with Xcode command-line tools (the script runs `swift`; it uses CoreGraphics, no
  other image tools).
- A **square** source image, at least **1024×1024 px** (PNG or JPG). Opaque is best.

## Generate the files for one icon

```bash
tool/app_icons/generate_event_icon.sh tool/app_icons/source/christmas.jpg christmas AppIconChristmas
# optional 4th argument: crop percent per side (0–20), to trim a border in the artwork
tool/app_icons/generate_event_icon.sh tool/app_icons/source/new_year.jpg new_year AppIconNewYear 4
```

Arguments: `<source> <icon_id> <IosAppIconName> [crop_percent]`

- `icon_id`: lower case, `a-z 0-9 _`, starts with a letter, not `default`. This is the id
  used in Firebase (`active_icon`).
- `IosAppIconName`: `AppIcon` + PascalCase (for example `AppIconChristmas`).

It writes:

| Platform | Files |
|---|---|
| Android | `android/app/src/main/res/mipmap-{m,h,xh,xxh,xxxh}dpi/ic_launcher_<id>.png` (legacy 48dp) and `ic_launcher_<id>_foreground.png` (adaptive, 108dp canvas); `mipmap-anydpi-v26/ic_launcher_<id>.xml`; `values/ic_launcher_<id>_background.xml` |
| iOS | `ios/Runner/Assets.xcassets/<IosAppIconName>.appiconset/` (same 21 sizes as `AppIcon`) |
| Preview | `build/app_icon_previews/<id>_preview.png` — circle, squircle and iOS masks side by side |

**Always open the preview** and check nothing important is cut off by the round mask. On
Android the artwork is scaled into the 66dp safe zone with a soft edge, and the background
layer uses the artwork's edge colour, so round and squircle masks don't clip it. The script
warns if the corners are not near the edge colour.

## Register a new icon (code changes)

After generating the files, add the id in **all four** places, then ship an app update:

1. `lib/core/app_icon/app_icon_registry.dart` — `AppIconRegistry.bundled()`.
2. `android/app/src/main/AndroidManifest.xml` — a new `<activity-alias>` copied from an
   existing one, `android:enabled="false"`, `android:icon="@mipmap/ic_launcher_<id>"`.
3. `android/app/src/main/kotlin/.../DynamicIconHandler.kt` — `ALIASES`.
4. iOS: `ios/Runner/AppDelegate.swift` — `DynamicIconHandler.icons`, and add the set name to
   `ASSETCATALOG_COMPILER_ALTERNATE_APPICON_NAMES` in all three Runner build configurations
   of `ios/Runner.xcodeproj/project.pbxproj` (Xcode: Runner target → Build Settings →
   *Alternate App Icon Sets*).

Never remove an alias that a released version may have enabled without a migration — a
phone with that alias enabled would lose its launcher entry after the update.

## Notes

- Re-running `flutter_launcher_icons` (pubspec) regenerates only the normal `ic_launcher`
  and `AppIcon`; it does not touch event icons.
- Source images live in `source/`. Keep them so icons can be regenerated.
