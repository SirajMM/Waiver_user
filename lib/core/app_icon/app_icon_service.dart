import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';

import 'app_icon_constants.dart';
import 'app_icon_result.dart';

/// Port to the platform's launcher-icon API. Implemented over a MethodChannel in
/// the app and by fakes in tests.
abstract interface class AppIconService {
  /// Logical ids the native side has installed (always includes `default`).
  Future<Set<String>> getSupportedIcons();

  /// Logical id of the icon the launcher shows now, or null if unknown.
  Future<String?> getCurrentIcon();

  /// Switches to [iconId]. Never throws.
  Future<AppIconResult> changeIcon(String iconId);

  /// Switches back to the primary icon. Never throws.
  Future<AppIconResult> restoreDefault();
}

/// [AppIconService] over the `com.waiver.client/dynamic_icon` MethodChannel.
///
/// Native error codes: `INVALID_ARGUMENT`, `UNSUPPORTED_ICON`,
/// `UNSUPPORTED_PLATFORM`, `APP_NOT_ACTIVE` (iOS, retried on next resume),
/// `NATIVE_FAILURE`.
class MethodChannelAppIconService implements AppIconService {
  /// Creates the service. [channel] and [isMobile] are injectable for tests.
  MethodChannelAppIconService({MethodChannel? channel, bool? isMobile})
      : _channel = channel ?? const MethodChannel(AppIconConstants.channelName),
        _isMobile = isMobile ?? (!kIsWeb && (Platform.isAndroid || Platform.isIOS));

  final MethodChannel _channel;
  final bool _isMobile;

  @override
  Future<Set<String>> getSupportedIcons() async {
    if (!_isMobile) return const {AppIconConstants.defaultIconId};
    try {
      final list = await _channel.invokeListMethod<String>('getSupportedIcons');
      return {AppIconConstants.defaultIconId, ...?list};
    } on PlatformException {
      return const {AppIconConstants.defaultIconId};
    } on MissingPluginException {
      return const {AppIconConstants.defaultIconId};
    }
  }

  @override
  Future<String?> getCurrentIcon() async {
    if (!_isMobile) return null;
    try {
      return await _channel.invokeMethod<String>('getCurrentAppIcon');
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  @override
  Future<AppIconResult> changeIcon(String iconId) =>
      _invoke('changeAppIcon', <String, Object?>{'iconId': iconId});

  @override
  Future<AppIconResult> restoreDefault() => _invoke('restoreDefaultIcon', null);

  Future<AppIconResult> _invoke(String method, Object? arguments) async {
    if (!_isMobile) return const AppIconUnsupported('platform');
    try {
      await _channel.invokeMethod<Object?>(method, arguments);
      return const AppIconChanged();
    } on MissingPluginException {
      return const AppIconUnsupported('no native handler');
    } on PlatformException catch (e) {
      switch (e.code) {
        case 'UNSUPPORTED_PLATFORM':
          return AppIconUnsupported(e.message ?? e.code);
        case 'APP_NOT_ACTIVE':
          return AppIconDeferred(e.message ?? e.code);
        default:
          return AppIconFailed(e.code, e.message ?? '');
      }
    }
  }
}
