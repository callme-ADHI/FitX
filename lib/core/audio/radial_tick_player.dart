import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;
import 'package:flutter/services.dart';

/// Plays an ultra-low-latency mechanical detent tick sound when switching
/// radial nav items. Uses a pre-warmed native FastMixer AudioTrack stream
/// on Android and AVAudioPlayer (.ambient) on iOS so ticks stay instant and
/// audible even if OS touch-sounds are muted, with safe fallback elsewhere.
class RadialTickPlayer {
  RadialTickPlayer._();

  static const MethodChannel channel = MethodChannel(
    'com.fitx.fitx/radial_audio',
  );

  static Future<void> warmUp() async {
    try {
      await channel.invokeMethod<void>('warmUp');
    } on MissingPluginException {
      // Desktop / test target without native runner audio channel.
    } on PlatformException {
      // Never block UI gesture handling.
    }
  }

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

  static Future<void> coolDown() async {
    try {
      await channel.invokeMethod<void>('coolDown');
    } on MissingPluginException {
      // Desktop / test target.
    } on PlatformException {
      // Never block UI gesture handling.
    }
  }
}
