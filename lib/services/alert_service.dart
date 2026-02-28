import 'package:flutter/foundation.dart';
import 'package:vibration/vibration.dart';
import 'package:audioplayers/audioplayers.dart';
import '../config/app_config.dart';

/// Service for handling alerts (vibration, sounds, etc.)
class AlertService {
  DateTime? _lastAlertTime;
  bool _hasAlerted = false;
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isPlayingContinuousAlert = false;

  bool get hasAlerted => _hasAlerted;
  bool get isPlayingAlert => _isPlayingContinuousAlert;

  void dispose() {
    stopContinuousAlert();
    _audioPlayer.dispose();
  }

  Future<void> startContinuousAlert({bool isDanger = true}) async {
    if (_isPlayingContinuousAlert) {
      return;
    }

    try {
      _isPlayingContinuousAlert = true;

      await _audioPlayer.setReleaseMode(ReleaseMode.loop);
      await _audioPlayer.setVolume(isDanger ? 1.0 : 0.7);

      await _audioPlayer.play(
        AssetSource('Sound/mixkit-repeating-arcade-beep-1084.wav'),
      );

      debugPrint(
        '[ALERT] ${isDanger ? "DANGER" : "WARNING"} alert started (looping)',
      );
    } catch (e) {
      debugPrint('[ERROR] Audio playback failed: $e');
      _isPlayingContinuousAlert = false;
    }
  }

  Future<void> stopContinuousAlert() async {
    if (!_isPlayingContinuousAlert) {
      return;
    }

    try {
      await _audioPlayer.stop();
      _isPlayingContinuousAlert = false;
      debugPrint('[INFO] Alert sound stopped');
    } catch (e) {
      debugPrint('[ERROR] Failed to stop audio: $e');
    }
  }

  Future<void> triggerVibration() async {
    try {
      bool? hasVibrator = await Vibration.hasVibrator();
      if (hasVibrator == true) {
        await Vibration.vibrate(duration: AppConfig.vibrationDuration);
        debugPrint('[ALERT] Danger vibration triggered');
      }
    } catch (e) {
      debugPrint('[ERROR] Vibration failed: $e');
    }
  }

  Future<void> triggerWarningVibration() async {
    try {
      bool? hasVibrator = await Vibration.hasVibrator();
      if (hasVibrator == true) {
        await Vibration.vibrate(duration: 200);
        await Future.delayed(const Duration(milliseconds: 100));
        await Vibration.vibrate(duration: 200);
        debugPrint('[WARNING] Warning vibration triggered');
      }
    } catch (e) {
      debugPrint('[ERROR] Vibration failed: $e');
    }
  }

  bool shouldTriggerAlert() {
    final now = DateTime.now();

    if (!_hasAlerted) {
      _hasAlerted = true;
      _lastAlertTime = now;
      return true;
    }

    if (_lastAlertTime != null &&
        now.difference(_lastAlertTime!).inSeconds >
            AppConfig.alertThrottleSeconds) {
      _lastAlertTime = now;
      return true;
    }

    return false;
  }

  void resetAlertState() {
    _hasAlerted = false;
    _lastAlertTime = null;
    debugPrint('[INFO] Alert state reset');
  }

  int? getSecondsSinceLastAlert() {
    if (_lastAlertTime == null) return null;
    return DateTime.now().difference(_lastAlertTime!).inSeconds;
  }
}
