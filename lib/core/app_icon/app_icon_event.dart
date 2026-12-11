/// One scheduled icon: show [iconId] from [startUtc] (inclusive) to [endUtc]
/// (inclusive).
///
/// Schema v1 holds a single event. A future schema can hold a list with priorities
/// and reuse this type.
class AppIconEvent {
  /// Creates an event. Dates are converted to UTC.
  AppIconEvent({required this.iconId, required DateTime start, required DateTime end})
      : startUtc = start.toUtc(),
        endUtc = end.toUtc();

  /// Logical icon id from the registry.
  final String iconId;

  /// First moment the icon applies, in UTC.
  final DateTime startUtc;

  /// Last moment the icon applies, in UTC.
  final DateTime endUtc;

  /// Whether [nowUtc] falls inside the event window.
  bool isActiveAt(DateTime nowUtc) {
    final now = nowUtc.toUtc();
    return !now.isBefore(startUtc) && !now.isAfter(endUtc);
  }

  @override
  String toString() =>
      'AppIconEvent($iconId, ${startUtc.toIso8601String()} -> ${endUtc.toIso8601String()})';
}
