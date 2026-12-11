import 'app_icon_constants.dart';

/// The icons bundled in this build, by logical id.
///
/// Logical ids are what Firebase Console uses (`christmas`) and what crosses the
/// MethodChannel. Each platform maps them to its own native names (Android activity
/// alias + mipmap, iOS appiconset), so Dart never needs native names.
///
/// To add an icon: bundle its assets (tool/app_icons/README.md), register it in the
/// native maps, and add its id here. No other Dart code changes.
class AppIconRegistry {
  /// Creates a registry. [ids] must contain [defaultId].
  AppIconRegistry({required Set<String> ids, this.defaultId = AppIconConstants.defaultIconId})
      : ids = Set.unmodifiable(ids) {
    assert(ids.contains(defaultId), 'registry must contain the default icon');
  }

  /// Icons shipped in this release.
  factory AppIconRegistry.bundled() => AppIconRegistry(ids: const {
        AppIconConstants.defaultIconId,
        'christmas',
        'new_year_eve',
        'new_year',
      });

  /// Every logical id this build knows.
  final Set<String> ids;

  /// The primary icon's logical id.
  final String defaultId;

  /// Whether [id] is an icon bundled in this build.
  bool isKnown(String? id) => id != null && ids.contains(id);

  /// Restricts the registry to ids the native side reports as installed, so a
  /// mismatch between Dart and a native project can't lead to a failing switch.
  /// The default icon is always kept.
  AppIconRegistry restrictTo(Iterable<String> nativeIds) =>
      AppIconRegistry(ids: {defaultId, ...ids.intersection(nativeIds.toSet())}, defaultId: defaultId);
}
