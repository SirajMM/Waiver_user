---
type: feature
area: appicon
title: Seasonal app icons (Christmas, New Year's Eve, New Year) switched from Firebase Remote Config
authors: [MuhammmadSiraj]
branch: feature/dynamic-app-icon
cr: CR-6.0.34-04
after_the_fact: false
---

## What changed and why
The app can now show a seasonal launcher icon for a set period. The marketing team
schedules it in Firebase Remote Config, so no app release is needed per event. Three icons
ship with the app: `christmas`, `new_year_eve`, `new_year`. Any problem with the config
(switch off, missing or broken JSON, unknown icon, bad dates, outside the dates,
unsupported schema) falls back to the normal icon. Startup is never delayed and the
feature never crashes the app.

The config supports **schema v2**, a list of up to 20 events. The whole season
(Christmas → New Year's Eve → New Year) is published once. Each device switches on
its own clock at each start date, even offline, so nobody has to republish at
midnight. Back-to-back events have no gap. Schema v1 (one event) still works.

## How it works (logic)
- **Dart core, `lib/core/app_icon/`:**
  - `AppIconConfig.resolve` is a pure function. It takes the flag, the raw JSON, the
    current UTC time and the known icons, and returns the target icon plus the reason.
  - Schema v2 rules (CR D14):
    - An event with an unknown icon is skipped; the others still work.
    - One bad date rejects the whole config (default icon), so a typo can't show the
      wrong icon.
    - When events overlap, the one that started latest wins; ties go to the earlier
      entry. So with back-to-back events (end = next start) the next event wins at
      the shared instant.
    - Size cap 8 KB (was 4 KB), at most 20 events.
  - `AppIconManager` is a GetX service that runs a sync:
    - at start (after `runApp`, not awaited);
    - on resume;
    - on Android, on pause.
  - Repeat calls join the running sync. The manager compares the target with the icon
    the **native side** reports. It stores the result only after the native call
    succeeds. A failed target is not retried for 24 h.
  - Remote values are fetched at most every 12 h with a 10 s timeout. Offline, the
    cached values are used.
- **Channel `com.waiver.client/dynamic_icon`:** `changeAppIcon`, `getCurrentAppIcon`,
  `getSupportedIcons`, `restoreDefaultIcon`.
- **Android:**
  - The launcher entry moved from `MainActivity` to four `activity-alias`es
    (`LauncherDefault`, `LauncherChristmas`, `LauncherNewYearEve`, `LauncherNewYear`).
  - `LauncherAliasSwitcher` enables the target first, then disables the others with
    `DONT_KILL_APP`, so there is always one launcher entry.
  - The switch is applied **only when the app goes to the background**. Android closes
    the screen if the alias it was opened from is disabled while it is visible (CR D13).
- **iOS:**
  - Uses Apple's `setAlternateIconName`, and only while the app is active.
  - Alternate icon sets are added to `Assets.xcassets` and listed in
    `ASSETCATALOG_COMPILER_ALTERNATE_APPICON_NAMES`.
- **Assets:** `tool/app_icons/generate_event_icon.sh` builds the Android mipmaps,
  adaptive icons and iOS icon sets from one source image.

## Tests added and results
Full list: `documents/v6.0.34/alpha/v6.0.34 - Alpha Test Cases.md`. Test-code IDs in brackets.

| ID | Case | Result |
|---|---|---|
| APPICON-001 – 007 | Config parsing and resolution: valid, flag off, missing, malformed, over the size cap, bad schema, disabled, unknown icon, invalid/non-UTC/reversed dates, not started, expired, inclusive bounds (U01–U16) | ✅ |
| APPICON-008 – 015 | Manager: change and store after success, already active, concurrent syncs join, failure not retried for 24 h, offline cache, 12 h fetch throttle, deferred/unsupported store nothing, never throws, icon missing natively (U20–U31) | ✅ |
| APPICON-016 | Android: foreground defers, pause applies once (U32–U35) | ✅ |
| APPICON-017 | MethodChannel error mapping (U40–U45) | ✅ |
| APPICON-034 – 037 | Schema v2: season timing, midnight hand-over with no gap, overlap and tie rules, reasons between events, unknown icon skipped, bad date rejects all, malformed lists, 20 events fit the cap (U46–U54) | ✅ |
| APPICON-038 | Manager walks a v2 season offline from one cached config (U55) | ✅ |
| | **Dart: 48 passed, 0 failed** (`very_good test test/app_icon`, 2026-12-12) | ✅ |
| APPICON-018 | Android JUnit alias switch logic (K01–K09) | ✅ 9/9 |
| APPICON-019 – 021 | API 35 emulator via `flutter drive`: icons listed, same-icon no-op, unknown icon rejected (D01, D03, D04) | ✅ 3 passed, 1 skipped |
| APPICON-022 | Full switch cycle (D02), iOS only | ⏭ skipped on Android by design (D13); iOS not run |
| APPICON-023 – 025 | Android end to end with Firebase test condition, flag off, pinned shortcut | ⏭ needs a Firebase test condition |
| APPICON-026 | iOS XCTest (I01–I05) | ⏭ no iOS simulator runtime on this Mac |
| APPICON-027 | iOS build: Swift compiles (arm64 + x86_64), built plist has `CFBundleAlternateIcons` with the 3 sets, primary `AppIcon` unchanged | ✅ compile and asset steps; ⚠ final link failed on `Pods_Runner` not found (CocoaPods environment), no app bundle |
| APPICON-028 | iOS manual switch and system alert | ⏭ |
| APPICON-039 | Device: v2 season published once, device clock moved into each event | ⏭ needs a Firebase test condition |
| APPICON-029 – 033 | Parity: launch via `LauncherDefault` ✅, `MainActivity` unchanged ✅, notification tap ⏭, `force_update` unchanged ✅ (review), iOS primary icon ✅ | 4 ✅ 1 ⏭ |

## Bugs fixed
- During development: switching the icon while the app was open on Android closed the
  app's screen. The switch now waits until the app is in the background.
- **Security (SEC-005):** `MyHttpOverrides` accepted any TLS certificate in every build.
  It is now installed only in debug builds (`kDebugMode`), so release and profile builds
  check certificates again. Production (`api.waiverapp.in`) has a valid certificate.
  The UAT host could not be checked (connection reset); if it uses a self-signed
  certificate, UAT release builds will now fail to connect.
- **Remote Config throttling (SEC-006):** `home_controller` fetched Remote Config with a
  zero minimum interval in every build. Release builds now use a 1-hour interval; debug
  builds keep zero. A new `force_update` value can take up to an hour to reach a user.

## Notes for users / upgrade steps
- **Android:** the icon changes after the user leaves the app. The next open starts the
  app fresh. Some launchers remove or move a pinned home-screen shortcut when the icon
  changes. The app stays in the app drawer. This was accepted as a known issue.
- **iOS:** the system shows "You have changed the icon for Waiver". This cannot be
  turned off.
- **Operators:** see `documents/v6.0.34/alpha/v6.0.34 - Dynamic App Icon - Firebase Setup.md`
  for the parameters, the UTC dates and the event schedule. Use schema v2 and publish
  the whole season at least a day before the first event.
- **When the icon changes:** the app decides when it starts, resumes or (Android)
  goes to the background. A phone where the app is never opened keeps its current
  icon until the next open. Neither Android nor iOS lets the app change its icon
  without running.
- **Developers:** `flutter run` starts the app through `LauncherDefault`. If a test
  device is left on an event icon, uninstall the debug app before running again.

## Technical notes
- **Remote Config parameters:** `dynamic_app_icon_enabled` (bool),
  `dynamic_app_icon_config` (JSON, schema v1 or v2). The module does not change the shared
  Remote Config settings or defaults.
- **New test-only dependency:** `junit:junit:4.13.2` (EPL-1.0, approved, not shipped).
  No new runtime dependencies.
- **Integration test:** `integration_test/app_icon_test.dart` with
  `test_driver/integration_test.dart`. Run it with:

  ```sh
  flutter drive --driver=test_driver/integration_test.dart --target=integration_test/app_icon_test.dart -d <device>
  ```
- **Release rule:** never remove a released `activity-alias`. A user on that icon would
  lose the launcher entry after updating.
- **iOS build:** Flutter 3.47 raises `IPHONEOS_DEPLOYMENT_TARGET` to 15.0 when it builds
  for iOS. That change was not kept on this branch. Decide it separately.

## Suggestions
- Restrict the Maps API keys in the manifest, `AppDelegate.swift` and
  `lib/backend/api/endpoints/urls.dart` by package name or bundle id and SHA in Google
  Cloud Console, and consider rotating them.
- Give the UAT server a valid certificate so debug builds no longer need
  `MyHttpOverrides`, then remove it.
- `test/widget_test.dart` is the unchanged Flutter counter template and always fails.
  Replace or delete it.
- Android only: a scheduled background switch (AlarmManager + boot receiver) at each
  event start, so the icon changes even if the app isn't opened that day. Not possible
  on iOS.
- Alert someone when an icon switch fails repeatedly (e.g. Crashlytics non-fatal). Not
  set up.
