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
  sniper,
  kamikaze,
  boss,
}

enum ShipSkin {
  vanguard,
  crimsonViper,
  neonPhantom,
  goldMaharaja,
}

extension ShipSkinMeta on ShipSkin {
  String get label {
    switch (this) {
      case ShipSkin.vanguard:
        return 'VANGUARD';
      case ShipSkin.crimsonViper:
        return 'CRIMSON VIPER';
      case ShipSkin.neonPhantom:
        return 'NEON PHANTOM';
      case ShipSkin.goldMaharaja:
        return 'GOLD MAHARAJA';
    }
  }

  Color get accentColor {
    switch (this) {
      case ShipSkin.vanguard:
        return const Color(0xFF00F5D4);
      case ShipSkin.crimsonViper:
        return const Color(0xFFFF2A6D);
      case ShipSkin.neonPhantom:
        return const Color(0xFFC77DFF);
      case ShipSkin.goldMaharaja:
        return const Color(0xFFFFBE0B);
    }
  }
}

enum SpaceTerrain {
  deepNebula,
  crimsonInferno,
  cyberMatrix,
  goldenGalaxy,
}

extension SpaceTerrainMeta on SpaceTerrain {
  String get label {
    switch (this) {
      case SpaceTerrain.deepNebula:
        return 'DEEP NEBULA';
      case SpaceTerrain.crimsonInferno:
        return 'CRIMSON INFERNO';
      case SpaceTerrain.cyberMatrix:
        return 'CYBER MATRIX';
      case SpaceTerrain.goldenGalaxy:
        return 'GOLDEN GALAXY';
    }
  }

  Color get accentColor {
    switch (this) {
      case SpaceTerrain.deepNebula:
        return const Color(0xFF38BDF8);
      case SpaceTerrain.crimsonInferno:
        return const Color(0xFFFF4D6D);
      case SpaceTerrain.cyberMatrix:
        return const Color(0xFF39FF14);
      case SpaceTerrain.goldenGalaxy:
        return const Color(0xFFFFBE0B);
    }
  }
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
    this.selectedSkin = ShipSkin.vanguard,
    this.selectedTerrain = SpaceTerrain.deepNebula,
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
  final ShipSkin selectedSkin;
  final SpaceTerrain selectedTerrain;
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
    ShipSkin? selectedSkin,
    SpaceTerrain? selectedTerrain,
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
      selectedSkin: selectedSkin ?? this.selectedSkin,
      selectedTerrain: selectedTerrain ?? this.selectedTerrain,
      bossHealthFraction:
          clearBoss ? null : (bossHealthFraction ?? this.bossHealthFraction),
      bossName: clearBoss ? null : (bossName ?? this.bossName),
      waveBannerText:
          clearWaveBanner ? null : (waveBannerText ?? this.waveBannerText),
    );
  }
}
