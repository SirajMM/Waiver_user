import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:waiver_user/backend/notification_service/notification_service.dart';
import 'package:waiver_user/backend/notification_service/ride_accepted_alert.dart';

/// Counts calls instead of playing audio; can be told to fail.
class _FakePlayer implements AlertPlayer {
  _FakePlayer({this.failPlay = false, this.failVibrate = false});

  final bool failPlay;
  final bool failVibrate;
  final List<String> played = [];
  final List<AudioContext> contexts = [];
  int vibrations = 0;

  @override
  Future<void> playOnce(String assetPath, AudioContext audioContext) async {
    if (failPlay) throw StateError('no audio');
    played.add(assetPath);
    contexts.add(audioContext);
  }

  @override
  Future<void> vibrate() async {
    if (failVibrate) throw StateError('no vibrator');
    vibrations++;
  }
}

void main() {
  late _FakePlayer player;

  setUp(() {
    player = _FakePlayer();
    RideAcceptedAlert.debugReset(player: player);
  });

  tearDown(RideAcceptedAlert.debugReset);

  test('SOUND-001 first accept for a ride plays once and vibrates', () async {
    await RideAcceptedAlert.playFor('ride-a');

    expect(player.played, ['sounds/ride_accepted.mp3']);
    expect(player.vibrations, 1);
  });

  test('SOUND-002 same ride does not replay; a new ride plays', () async {
    await RideAcceptedAlert.playFor('ride-a');
    await RideAcceptedAlert.playFor('ride-a');
    expect(player.played, hasLength(1));

    await RideAcceptedAlert.playFor('ride-b');
    expect(player.played, hasLength(2));
    expect(player.vibrations, 2);
  });

  test('SOUND-002b empty ride id plays nothing', () async {
    await RideAcceptedAlert.playFor('');
    expect(player.played, isEmpty);
    expect(player.vibrations, 0);
  });

  test('SOUND-003 uses alarm usage on Android and playback on iOS', () async {
    await RideAcceptedAlert.playFor('ride-a');
    final ctx = player.contexts.single;

    expect(ctx.android.usageType, AndroidUsageType.alarm);
    expect(ctx.android.contentType, AndroidContentType.sonification);
    expect(ctx.android.audioFocus, AndroidAudioFocus.gainTransientMayDuck);
    expect(ctx.iOS.category, AVAudioSessionCategory.playback);
    expect(ctx.iOS.options, contains(AVAudioSessionOptions.duckOthers));
  });

  test('SOUND-004 player errors are swallowed', () async {
    RideAcceptedAlert.debugReset(player: _FakePlayer(failPlay: true));
    await expectLater(RideAcceptedAlert.playFor('ride-a'), completes);
  });

  test('SOUND-004b a failing vibration still plays the sound', () async {
    final noVibrator = _FakePlayer(failVibrate: true);
    RideAcceptedAlert.debugReset(player: noVibrator);

    await RideAcceptedAlert.playFor('ride-a');
    expect(noVibrator.played, hasLength(1));
  });

  group('SOUND-010 notification channel per status', () {
    test('accepted, app running: quiet channel (app plays the sound)', () {
      expect(NotificationService.channelKeyFor('ACD', foreground: true),
          NotificationService.rideStatusQuietChannelKey);
    });

    test('accepted, app closed: channel with the custom sound', () {
      expect(NotificationService.channelKeyFor('ACD', foreground: false),
          NotificationService.rideAcceptedChannelKey);
    });

    test('other statuses keep the existing channel', () {
      for (final status in ['RDP', 'ONG', 'RDF', 'CAN', '']) {
        expect(NotificationService.channelKeyFor(status, foreground: true), 'high_importance_channel');
        expect(NotificationService.channelKeyFor(status, foreground: false), 'high_importance_channel');
      }
    });
  });
}
