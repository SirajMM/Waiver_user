/// Result of one native icon operation. Never thrown; always returned.
sealed class AppIconResult {
  const AppIconResult();
}

/// The native icon is now the requested one.
final class AppIconChanged extends AppIconResult {
  /// Creates a success result.
  const AppIconChanged();
}

/// The platform can't switch icons (unsupported OS/version, no native handler).
/// Not a failure: the app simply keeps its icon.
final class AppIconUnsupported extends AppIconResult {
  /// Creates an unsupported result with a log-only [reason].
  const AppIconUnsupported(this.reason);

  /// Why it is unsupported, for logs.
  final String reason;
}

/// The switch was not attempted now but may succeed later (iOS app not in the
/// foreground). Not recorded as a failure.
final class AppIconDeferred extends AppIconResult {
  /// Creates a deferred result with a log-only [reason].
  const AppIconDeferred(this.reason);

  /// Why it was deferred, for logs.
  final String reason;
}

/// The native call failed.
final class AppIconFailed extends AppIconResult {
  /// Creates a failure with the native error [code] and a log-only [message].
  const AppIconFailed(this.code, this.message);

  /// Error code from the channel (e.g. `UNSUPPORTED_ICON`, `NATIVE_FAILURE`).
  final String code;

  /// Detail for logs. Never shown to users.
  final String message;
}

/// What a whole sync did. Used for logs and tests.
enum AppIconSyncOutcome {
  /// The correct icon was already active; no native change was made.
  alreadyActive,

  /// The icon was switched.
  changed,

  /// The platform does not support switching.
  unsupported,

  /// The switch was postponed: iOS app not active, or Android app still in the
  /// foreground (applied on the next pause).
  deferred,

  /// The switch failed and was recorded; it won't be retried until the target
  /// changes or the back-off ends.
  failed,

  /// Skipped because the same target failed recently.
  skippedAfterFailure,

  /// An unexpected error was caught; the app continues normally.
  error,
}
