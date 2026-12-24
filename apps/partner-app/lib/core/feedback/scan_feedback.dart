import 'package:flutter/services.dart';

/// Haptic and sound cues for scan results, so staff don't have to look at the screen.
abstract interface class ScanFeedback {
  Future<void> success();
  Future<void> failure();
}

class DeviceScanFeedback implements ScanFeedback {
  const DeviceScanFeedback();

  @override
  Future<void> success() async {
    await HapticFeedback.mediumImpact();
    await SystemSound.play(SystemSoundType.click);
  }

  @override
  Future<void> failure() async {
    await HapticFeedback.heavyImpact();
    await Future<void>.delayed(const Duration(milliseconds: 120));
    await HapticFeedback.heavyImpact();
    await SystemSound.play(SystemSoundType.alert);
  }
}
