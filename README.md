# Waiver User (client app)

Flutter app for Waiver riders (Android and iOS). Documents live in [`documents/`](documents/README.md).

> This README is incomplete: only the parts below were written and checked so far.
> Full setup (prerequisites, Firebase files, signing) still needs to be documented.

## Tests

- Dart unit tests: `very_good test` (the team runs tests through Very Good CLI).
- Android JVM unit tests:

  ```sh
  cd android && ./gradlew :app:testDebugUnitTest
  ```

- On-device integration test for the app icon channel:

  ```sh
  flutter drive --driver=test_driver/integration_test.dart --target=integration_test/app_icon_test.dart -d <device-id>
  ```

## Seasonal app icon (Remote Config)

The launcher icon can switch to a bundled event icon (`christmas`, `new_year_eve`,
`new_year`). Two Firebase Remote Config parameters control it:
`dynamic_app_icon_enabled` and `dynamic_app_icon_config`. Any problem falls back to the
normal icon. With schema v2 the whole season (a list of events) is published once and
each phone switches on its own clock; the switch happens when the app is opened,
resumed or (Android) sent to the background.

- How to schedule an event:
  [Firebase setup guide](documents/v6.0.34/alpha/v6.0.34%20-%20Dynamic%20App%20Icon%20-%20Firebase%20Setup.md).
- How to add a new icon: [`tool/app_icons/README.md`](tool/app_icons/README.md).
- Code: `lib/core/app_icon/`; Android `DynamicIconHandler.kt` and
  `LauncherAliasSwitcher.kt`; iOS `ios/Runner/AppDelegate.swift`.
- **Android developers:** `flutter run` starts the app through the `LauncherDefault`
  alias. If your device is left on an event icon, uninstall the debug app before running
  again.
