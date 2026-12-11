import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart' show debugPrint, visibleForTesting;
import 'package:flutter/services.dart' show HapticFeedback;

/// Plays the "driver accepted your ride" sound.
///
/// Abstracted so tests can count plays without a real audio engine.
abstract class AlertPlayer {
  /// Plays the bundled alert asset once, using [audioContext].
  Future<void> playOnce(String assetPath, AudioContext audioContext);

  /// Gives the user a short vibration.
  Future<void> vibrate();
}

/// [AlertPlayer] backed by `audioplayers` and Flutter's haptics.
class AudioplayersAlertPlayer implements AlertPlayer {
  AudioPlayer? _player;

  @override
  Future<void> playOnce(String assetPath, AudioContext audioContext) async {
    // One reusable player: the sound is short and never overlaps itself.
    final player = _player ??= AudioPlayer(playerId: 'ride_accepted_alert');
    await player.setReleaseMode(ReleaseMode.stop);
    await player.setAudioContext(audioContext);
    await player.play(AssetSource(assetPath));
  }

  @override
  Future<void> vibrate() => HapticFeedback.vibrate();
}

/// Alerts the customer, once per ride, that a driver accepted the ride.
///
/// Plays on the Android alarm stream and the iOS `playback` session so the
/// sound is heard in silent / vibrate mode (CR-6.0.34-03).
class RideAcceptedAlert {
  RideAcceptedAlert._();

  /// Asset path relative to `assets/`, as `AssetSource` expects.
  static const String assetPath = 'sounds/ride_accepted.mp3';

  /// Alarm usage is not muted by silent mode or media volume; ducking lowers
  /// the user's music for the ~3 s sound instead of stopping it.
  static final AudioContext audioContext = AudioContext(
    android: const AudioContextAndroid(
      usageType: AndroidUsageType.alarm,
      contentType: AndroidContentType.sonification,
      audioFocus: AndroidAudioFocus.gainTransientMayDuck,
    ),
    iOS: AudioContextIOS(
      category: AVAudioSessionCategory.playback,
      options: const {AVAudioSessionOptions.duckOthers},
    ),
  );

  static AlertPlayer _player = AudioplayersAlertPlayer();

  // The same ACD push can arrive twice (duplicate delivery, or again via
  // onMessageOpenedApp when the notification is tapped).
  static String? _lastRideId;

  /// Replaces the player and clears the once-per-ride memory (tests only).
  @visibleForTesting
  static void debugReset({AlertPlayer? player}) {
    _player = player ?? AudioplayersAlertPlayer();
    _lastRideId = null;
  }

  /// Plays the sound and vibrates, unless it already played for [rideId].
  ///
  /// Never throws: a missing sound must not break the ride screen.
  static Future<void> playFor(String rideId) async {
    if (rideId.isEmpty || rideId == _lastRideId) return;
    _lastRideId = rideId;
    // Separate guards so a failing vibration still lets the sound play.
    try {
      await _player.vibrate();
    } catch (e) {
      debugPrint('RideAcceptedAlert: could not vibrate (${e.runtimeType})');
    }
    try {
      await _player.playOnce(assetPath, audioContext);
    } catch (e) {
      debugPrint('RideAcceptedAlert: could not play (${e.runtimeType})');
    }
  }
}
