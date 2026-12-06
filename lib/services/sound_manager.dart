import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Plays Indian meme & retro arcade SFX with rate-limiting and mute persistence.
class SoundManager {
  SoundManager();

  static const _muteKey = 'space_arcade_sfx_muted';

  final ValueNotifier<bool> mutedNotifier = ValueNotifier<bool>(false);
  final Map<String, DateTime> _lastPlayed = {};
  final List<AudioPlayer> _pool = [];
  int _poolIndex = 0;
  static const int _poolSize = 4;

  bool get isMuted => mutedNotifier.value;

  Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      mutedNotifier.value = prefs.getBool(_muteKey) ?? false;
    } catch (_) {
      mutedNotifier.value = false;
    }
  }

  Future<void> toggleMute() async {
    final next = !mutedNotifier.value;
    mutedNotifier.value = next;
    if (next) {
      for (final player in _pool) {
        try {
          await player.stop();
        } catch (_) {}
      }
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_muteKey, next);
    } catch (_) {}
  }

  Future<void> play(
    String fileName, {
    double volume = 0.85,
    Duration minInterval = const Duration(milliseconds: 140),
  }) async {
    if (isMuted || fileName.isEmpty) return;

    final now = DateTime.now();
    final prev = _lastPlayed[fileName];
    if (prev != null && now.difference(prev) < minInterval) {
      return;
    }
    _lastPlayed[fileName] = now;

    try {
      if (_pool.length < _poolSize) {
        _pool.add(AudioPlayer());
      }
      final player = _pool[_poolIndex % _pool.length];
      _poolIndex = (_poolIndex + 1) % _pool.length;

      await player.stop();
      await player.setVolume(volume.clamp(0.0, 1.0));
      await player.play(AssetSource('audio/$fileName'));
    } catch (_) {
      // Ignore audio errors in headless/test environments.
    }
  }

  Future<void> dispose() async {
    for (final player in _pool) {
      try {
        await player.dispose();
      } catch (_) {}
    }
    _pool.clear();
  }
}
