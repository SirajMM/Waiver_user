import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:waiver_user/core/app_icon/app_icon_constants.dart';
import 'package:waiver_user/core/app_icon/app_icon_result.dart';
import 'package:waiver_user/core/app_icon/app_icon_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel(AppIconConstants.channelName);
  final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final calls = <MethodCall>[];

  void handle(Future<Object?> Function(MethodCall call) handler) {
    messenger.setMockMethodCallHandler(channel, (call) {
      calls.add(call);
      return handler(call);
    });
  }

  setUp(calls.clear);
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  final service = MethodChannelAppIconService(isMobile: true);

  test('APPICON-U40 changeIcon sends the logical id', () async {
    handle((_) async => null);
    expect(await service.changeIcon('christmas'), isA<AppIconChanged>());
    expect(calls.single.method, 'changeAppIcon');
    expect(calls.single.arguments, {'iconId': 'christmas'});
  });

  test('APPICON-U41 restoreDefault uses its own method', () async {
    handle((_) async => null);
    await service.restoreDefault();
    expect(calls.single.method, 'restoreDefaultIcon');
  });

  test('APPICON-U42 error codes map to results', () async {
    for (final (code, type) in [
      ('UNSUPPORTED_PLATFORM', AppIconUnsupported),
      ('APP_NOT_ACTIVE', AppIconDeferred),
      ('UNSUPPORTED_ICON', AppIconFailed),
      ('NATIVE_FAILURE', AppIconFailed),
    ]) {
      handle((_) async => throw PlatformException(code: code));
      expect((await service.changeIcon('christmas')).runtimeType, type, reason: code);
    }
  });

  test('APPICON-U43 missing native handler is unsupported, not a crash', () async {
    expect(await service.changeIcon('christmas'), isA<AppIconUnsupported>());
    expect(await service.getCurrentIcon(), isNull);
    expect(await service.getSupportedIcons(), {'default'});
  });

  test('APPICON-U44 getSupportedIcons always includes default', () async {
    handle((_) async => ['christmas']);
    expect(await service.getSupportedIcons(), {'default', 'christmas'});
  });

  test('APPICON-U45 non-mobile platforms never call the channel', () async {
    handle((_) async => null);
    final desktop = MethodChannelAppIconService(isMobile: false);
    expect(await desktop.changeIcon('christmas'), isA<AppIconUnsupported>());
    expect(await desktop.getCurrentIcon(), isNull);
    expect(calls, isEmpty);
  });
}
