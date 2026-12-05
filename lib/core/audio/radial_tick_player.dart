import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;
import 'package:flutter/services.dart';

/// Plays a deterministic, crisp mechanical detent tick sound when switching
/// radial nav items. Uses a preloaded native SoundPool (Android) / AVAudioPlayer
/// (iOS) channel so ticks remain audible even if OS touch-sounds are muted,
/// with clean SystemSound fallback on desktop/other targets.
class RadialTickPlayer {
  RadialTickPlayer._();

  static const MethodChannel channel = MethodChannel(
    'com.fitx.fitx/radial_audio',
  );

  static Future<void> playTick() async {
    try {
      await channel.invokeMethod<void>('playTick');
    } on MissingPluginException {
      await SystemSound.play(
        defaultTargetPlatform == TargetPlatform.iOS
            ? SystemSoundType.tick
            : SystemSoundType.click,
      );
    } on PlatformException {
      // Never block UI gesture handling if audio channel is busy.
    }
  }
}
