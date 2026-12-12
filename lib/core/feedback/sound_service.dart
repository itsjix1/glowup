import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Short interface sounds in assets/sounds/.
enum Sfx { tap, check, uncheck, success }

/// Plays the interface sounds. They mix with other apps' audio and follow the
/// phone's silent mode (iOS ambient category, Android sonification usage).
/// Nothing plays until [init] has finished, or while [enabled] is false.
class SoundService {
  SoundService._();
  static final instance = SoundService._();

  /// The user's "Sounds" setting.
  final enabled = ValueNotifier<bool>(true);

  final _players = <Sfx, AudioPlayer>{};
  bool _ready = false;

  static final _context = AudioContext(
    android: const AudioContextAndroid(
      contentType: AndroidContentType.sonification,
      usageType: AndroidUsageType.assistanceSonification,
      audioFocus: AndroidAudioFocus.none,
    ),
    iOS: AudioContextIOS(category: AVAudioSessionCategory.ambient),
  );

  /// Configures the audio session and preloads every sound.
  Future<void> init({required bool enabled}) async {
    this.enabled.value = enabled;
    try {
      await AudioPlayer.global.setAudioContext(_context);
      for (final sfx in Sfx.values) {
        final player = AudioPlayer(playerId: 'sfx_${sfx.name}');
        await player.setAudioContext(_context);
        await player.setPlayerMode(PlayerMode.lowLatency);
        await player.setReleaseMode(ReleaseMode.stop);
        await player.setSource(AssetSource('sounds/${sfx.name}.wav'));
        _players[sfx] = player;
      }
      _ready = true;
    } catch (error) {
      // Sounds are optional; the app works the same without them.
      debugPrint('Sounds unavailable: $error');
    }
  }

  void play(Sfx sfx) {
    final player = _players[sfx];
    if (!_ready || !enabled.value || player == null) return;
    unawaited(() async {
      try {
        await player.stop();
        await player.resume();
      } catch (_) {
        // A sound that cannot play is skipped.
      }
    }());
  }
}

/// Sound and haptic pairs for the app's moments.
abstract final class AppFeedback {
  /// A habit or other toggle changed.
  static void toggle({required bool on}) {
    _haptic(HapticFeedback.selectionClick);
    SoundService.instance.play(on ? Sfx.check : Sfx.uncheck);
  }

  /// A choice changed (chips, switches), without sound.
  static void selection() => _haptic(HapticFeedback.selectionClick);

  /// A primary button was pressed.
  static void primary() {
    _haptic(HapticFeedback.lightImpact);
    SoundService.instance.play(Sfx.tap);
  }

  /// Something was completed: a check-in saved, all daily habits done, a
  /// guide timer finished.
  static void success() {
    _haptic(HapticFeedback.mediumImpact);
    SoundService.instance.play(Sfx.success);
  }

  static void _haptic(Future<void> Function() feedback) {
    unawaited(feedback().catchError((Object _) {}));
  }
}
