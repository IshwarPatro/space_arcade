import 'dart:convert';

import 'package:flutter/services.dart';

class CustomBossConfig {
  const CustomBossConfig({
    required this.id,
    required this.name,
    required this.sheet,
    required this.frames,
    required this.frameWidth,
    required this.frameHeight,
    required this.stepTime,
    this.introSound,
  });

  factory CustomBossConfig.fromJson(Map<String, dynamic> json) {
    return CustomBossConfig(
      id: json['id'] as String? ?? 'custom_boss',
      name: json['name'] as String? ?? 'MEME BOSS',
      sheet: json['sheet'] as String,
      frames: (json['frames'] as num?)?.toInt() ?? 1,
      frameWidth: (json['frameWidth'] as num?)?.toDouble() ?? 96.0,
      frameHeight: (json['frameHeight'] as num?)?.toDouble() ?? 96.0,
      stepTime: (json['stepTime'] as num?)?.toDouble() ?? 0.125,
      introSound: json['introSound'] as String?,
    );
  }

  final String id;
  final String name;
  final String sheet;
  final int frames;
  final double frameWidth;
  final double frameHeight;
  final double stepTime;
  final String? introSound;
}

class BossManifest {
  const BossManifest({this.bosses = const []});

  factory BossManifest.fromJsonString(String raw) {
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      return const BossManifest();
    }
    final list = decoded['bosses'];
    if (list is! List) {
      return const BossManifest();
    }
    final parsed = list
        .whereType<Map<String, dynamic>>()
        .where((item) => item['sheet'] is String)
        .map(CustomBossConfig.fromJson)
        .toList(growable: false);
    return BossManifest(bosses: parsed);
  }

  static const String assetPath = 'assets/images/bosses/bosses.json';

  final List<CustomBossConfig> bosses;

  bool get hasCustomBosses => bosses.isNotEmpty;

  CustomBossConfig? bossForWave(int wave) {
    if (bosses.isEmpty) return null;
    final bossIndex = ((wave / 3).ceil() - 1).clamp(0, 1 << 30);
    return bosses[bossIndex % bosses.length];
  }

  static Future<BossManifest> load() async {
    try {
      final raw = await rootBundle.loadString(assetPath);
      return BossManifest.fromJsonString(raw);
    } catch (_) {
      return const BossManifest();
    }
  }
}
