import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

class AppAudio {
  // Audio
  static const String notification = 'audio/notification_sound.mp3';
  static const String request = 'audio/request_sound.mp3';
  static const String beep = 'audio/beep.mp3';
  static const String loaderxpress = 'audio/loaderxpress.mp3';
}

AudioPlayer? _tripAcceptedPlayer;
DateTime? _lastTripAcceptedSoundPlayedAt;

Future<void> playTripAcceptedSound() async {
  final now = DateTime.now();
  if (_lastTripAcceptedSoundPlayedAt != null &&
      now.difference(_lastTripAcceptedSoundPlayedAt!).inMilliseconds < 1500) {
    return;
  }
  _lastTripAcceptedSoundPlayedAt = now;
  try {
    _tripAcceptedPlayer?.stop();
    _tripAcceptedPlayer?.dispose();
  } catch (_) {}
  try {
    _tripAcceptedPlayer = AudioPlayer();
    try {
      await _tripAcceptedPlayer!.play(AssetSource('audio/loaderxpress.mp3'));
    } catch (_) {
      await _tripAcceptedPlayer!.play(AssetSource('loaderxpress.mp3'));
    }
  } catch (e) {
    debugPrint('Error playing trip accepted sound: $e');
  }
}
