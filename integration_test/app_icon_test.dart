// On-device check of the native icon handlers through the real MethodChannel.
// Does not start the full app or Firebase.
//
// Run: flutter drive --driver=test_driver/integration_test.dart \
//        --target=integration_test/app_icon_test.dart -d <device>
//
// Android: switching icons while the app is in the foreground closes the app's task
// (the system finishes a task whose launch alias is disabled), so the full switch
// cycle (D02) runs only on iOS. On Android the switch is checked with adb; see the
// Alpha Test Cases (APPICON-M*). On iOS the system shows an "icon changed" alert.
import 'dart:io' show Platform;

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:waiver_user/core/app_icon/app_icon_result.dart';
import 'package:waiver_user/core/app_icon/app_icon_service.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  final service = MethodChannelAppIconService();

  testWidgets('APPICON-D01 native side lists the bundled icons', (_) async {
    expect(await service.getSupportedIcons(), {'default', 'christmas', 'new_year_eve', 'new_year'});
    expect(await service.getCurrentIcon(), isIn(['default', 'christmas', 'new_year_eve', 'new_year']));
  });

  testWidgets('APPICON-D02 switch to each event icon and back (iOS)', (_) async {
    expect(await service.restoreDefault(), isA<AppIconChanged>());
    expect(await service.getCurrentIcon(), 'default');
    for (final id in ['christmas', 'new_year_eve', 'new_year']) {
      expect(await service.changeIcon(id), isA<AppIconChanged>(), reason: id);
      expect(await service.getCurrentIcon(), id);
      expect(await service.changeIcon(id), isA<AppIconChanged>(), reason: '$id again');
    }
    expect(await service.restoreDefault(), isA<AppIconChanged>());
    expect(await service.getCurrentIcon(), 'default');
  }, skip: Platform.isAndroid);

  testWidgets('APPICON-D03 switching to the current icon is a no-op success', (_) async {
    final current = (await service.getCurrentIcon())!;
    expect(await service.changeIcon(current), isA<AppIconChanged>());
    expect(await service.getCurrentIcon(), current);
  });

  testWidgets('APPICON-D04 unknown icon is rejected, icon unchanged', (_) async {
    final before = await service.getCurrentIcon();
    final r = await service.changeIcon('easter');
    expect(r, isA<AppIconFailed>());
    expect((r as AppIconFailed).code, 'UNSUPPORTED_ICON');
    expect(await service.getCurrentIcon(), before);
  });
}
