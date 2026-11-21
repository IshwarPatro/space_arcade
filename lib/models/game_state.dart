import 'package:flutter/material.dart';

enum GamePhase {
  menu,
  playing,
  paused,
  gameOver,
}

enum EnemyType {
  scout,
  striker,
  heavy,
  boss,
}

enum PowerUpType {
  rapidFire,
  tripleShot,
  shield,
  repair,
}

extension PowerUpMeta on PowerUpType {
  String get label {
    switch (this) {
      case PowerUpType.rapidFire:
        return 'RAPID';
      case PowerUpType.tripleShot:
        return 'SPREAD';
      case PowerUpType.shield:
        return 'SHIELD';
      case PowerUpType.repair:
        return 'REPAIR';
    }
  }

  Color get color {
    switch (this) {
      case PowerUpType.rapidFire:
        return const Color(0xFFFFB703);
      case PowerUpType.tripleShot:
        return const Color(0xFF00F5D4);
      case PowerUpType.shield:
        return const Color(0xFF3A86FF);
      case PowerUpType.repair:
        return const Color(0xFF4ADE80);
    }
  }

  IconData get icon {
    switch (this) {
      case PowerUpType.rapidFire:
        return Icons.bolt;
      case PowerUpType.tripleShot:
        return Icons.call_split;
      case PowerUpType.shield:
        return Icons.shield;
      case PowerUpType.repair:
        return Icons.favorite;
    }
  }
}

class HudSnapshot {
  const HudSnapshot({
    this.score = 0,
    this.highScore = 0,
    this.bestWave = 1,
    this.wave = 1,
    this.lives = 3,
    this.maxLives = 5,
    this.enemiesDefeated = 0,
    this.combo = 0,
    this.isNewHighScore = false,
    this.hasShield = false,
    this.rapidFireRemaining = 0,
    this.tripleShotRemaining = 0,
    this.bossHealthFraction,
    this.bossName,
    this.waveBannerText,
  });

  final int score;
  final int highScore;
  final int bestWave;
  final int wave;
  final int lives;
  final int maxLives;
  final int enemiesDefeated;
  final int combo;
  final bool isNewHighScore;
  final bool hasShield;
  final double rapidFireRemaining;
  final double tripleShotRemaining;
  final double? bossHealthFraction;
  final String? bossName;
  final String? waveBannerText;

  HudSnapshot copyWith({
    int? score,
    int? highScore,
    int? bestWave,
    int? wave,
    int? lives,
    int? maxLives,
    int? enemiesDefeated,
    int? combo,
    bool? isNewHighScore,
    bool? hasShield,
    double? rapidFireRemaining,
    double? tripleShotRemaining,
    double? bossHealthFraction,
    bool clearBoss = false,
    String? bossName,
    String? waveBannerText,
    bool clearWaveBanner = false,
  }) {
    return HudSnapshot(
      score: score ?? this.score,
      highScore: highScore ?? this.highScore,
      bestWave: bestWave ?? this.bestWave,
      wave: wave ?? this.wave,
      lives: lives ?? this.lives,
      maxLives: maxLives ?? this.maxLives,
      enemiesDefeated: enemiesDefeated ?? this.enemiesDefeated,
      combo: combo ?? this.combo,
      isNewHighScore: isNewHighScore ?? this.isNewHighScore,
      hasShield: hasShield ?? this.hasShield,
      rapidFireRemaining: rapidFireRemaining ?? this.rapidFireRemaining,
      tripleShotRemaining: tripleShotRemaining ?? this.tripleShotRemaining,
      bossHealthFraction:
          clearBoss ? null : (bossHealthFraction ?? this.bossHealthFraction),
      bossName: clearBoss ? null : (bossName ?? this.bossName),
      waveBannerText:
          clearWaveBanner ? null : (waveBannerText ?? this.waveBannerText),
    );
  }
}
