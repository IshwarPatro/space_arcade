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
  jellyfish,
  bomber,
  sentinel,
  cthulhu,
  seraphGod,
  boss,
}

enum BossVariant {
  dreadnought,
  solarLeviathan,
  voidWeaver,
  cyberHydra,
}

extension BossVariantMeta on BossVariant {
  String get title {
    switch (this) {
      case BossVariant.dreadnought:
        return 'DREADNOUGHT';
      case BossVariant.solarLeviathan:
        return 'SOLAR LEVIATHAN';
      case BossVariant.voidWeaver:
        return 'VOID WEAVER';
      case BossVariant.cyberHydra:
        return 'CYBER HYDRA';
    }
  }

  Color get color {
    switch (this) {
      case BossVariant.dreadnought:
        return const Color(0xFFFF006E);
      case BossVariant.solarLeviathan:
        return const Color(0xFFFF9F1C);
      case BossVariant.voidWeaver:
        return const Color(0xFFC77DFF);
      case BossVariant.cyberHydra:
        return const Color(0xFF39FF14);
    }
  }
}

enum ShipSkin {
  vanguard,
  crimsonViper,
  neonPhantom,
  goldMaharaja,
  cyberHornet,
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
      case ShipSkin.cyberHornet:
        return 'CYBER HORNET';
    }
  }

  String get weaponStyle {
    switch (this) {
      case ShipSkin.vanguard:
        return 'PULSE LASER';
      case ShipSkin.crimsonViper:
        return 'TWIN RAPID';
      case ShipSkin.neonPhantom:
        return 'SPREAD FAN';
      case ShipSkin.goldMaharaja:
        return 'HEAVY RAIL 2X';
      case ShipSkin.cyberHornet:
        return 'GREEN LASER';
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
      case ShipSkin.cyberHornet:
        return const Color(0xFF39FF14);
    }
  }
}

enum StarSystem {
  solarFrontier,
  infernoRift,
  quantumCore,
}

extension StarSystemMeta on StarSystem {
  String get label {
    switch (this) {
      case StarSystem.solarFrontier:
        return 'SOLAR FRONTIER';
      case StarSystem.infernoRift:
        return 'INFERNO RIFT';
      case StarSystem.quantumCore:
        return 'QUANTUM CORE';
    }
  }
}

enum SpaceTerrain {
  deepNebula,
  asteroidBelt,
  crimsonInferno,
  solarCorona,
  cyberMatrix,
  voidSingularity,
}

extension SpaceTerrainMeta on SpaceTerrain {
  String get label {
    switch (this) {
      case SpaceTerrain.deepNebula:
        return 'DEEP NEBULA';
      case SpaceTerrain.asteroidBelt:
        return 'ASTEROID BELT';
      case SpaceTerrain.crimsonInferno:
        return 'CRIMSON INFERNO';
      case SpaceTerrain.solarCorona:
        return 'SOLAR CORONA';
      case SpaceTerrain.cyberMatrix:
        return 'CYBER MATRIX';
      case SpaceTerrain.voidSingularity:
        return 'VOID SINGULARITY';
    }
  }

  StarSystem get system {
    switch (this) {
      case SpaceTerrain.deepNebula:
      case SpaceTerrain.asteroidBelt:
        return StarSystem.solarFrontier;
      case SpaceTerrain.crimsonInferno:
      case SpaceTerrain.solarCorona:
        return StarSystem.infernoRift;
      case SpaceTerrain.cyberMatrix:
      case SpaceTerrain.voidSingularity:
        return StarSystem.quantumCore;
    }
  }

  Color get accentColor {
    switch (this) {
      case SpaceTerrain.deepNebula:
        return const Color(0xFF38BDF8);
      case SpaceTerrain.asteroidBelt:
        return const Color(0xFF94A3B8);
      case SpaceTerrain.crimsonInferno:
        return const Color(0xFFFF4D6D);
      case SpaceTerrain.solarCorona:
        return const Color(0xFFFF9F1C);
      case SpaceTerrain.cyberMatrix:
        return const Color(0xFF39FF14);
      case SpaceTerrain.voidSingularity:
        return const Color(0xFFC77DFF);
    }
  }
}

enum PowerUpType {
  rapidFire,
  tripleShot,
  shield,
  goldenShield,
  nuke,
  heavyLaser,
  redRotate,
  goldenRotate,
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
      case PowerUpType.goldenShield:
        return 'GOLD SHIELD';
      case PowerUpType.nuke:
        return 'NUKE';
      case PowerUpType.heavyLaser:
        return 'HEAVY LASER';
      case PowerUpType.redRotate:
        return 'RED ROTATE';
      case PowerUpType.goldenRotate:
        return 'GOLD ROTATE';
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
      case PowerUpType.goldenShield:
        return const Color(0xFFFFD700);
      case PowerUpType.nuke:
        return const Color(0xFFFF4D00);
      case PowerUpType.heavyLaser:
        return const Color(0xFFFF1744);
      case PowerUpType.redRotate:
        return const Color(0xFFFF2A6D);
      case PowerUpType.goldenRotate:
        return const Color(0xFFFFD700);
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
      case PowerUpType.goldenShield:
        return Icons.verified_user;
      case PowerUpType.nuke:
        return Icons.local_fire_department;
      case PowerUpType.heavyLaser:
        return Icons.flash_on;
      case PowerUpType.redRotate:
        return Icons.autorenew;
      case PowerUpType.goldenRotate:
        return Icons.sync;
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
    this.overdriveCharge = 0.0,
    this.nukeCount = 0,
    this.isNewHighScore = false,
    this.hasShield = false,
    this.goldenShieldHp = 0,
    this.goldenShieldMaxHp = 0,
    this.rapidFireRemaining = 0,
    this.tripleShotRemaining = 0,
    this.redRotateRemaining = 0,
    this.hasGoldenRotate = false,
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
  final double overdriveCharge;
  final int nukeCount;
  final bool isNewHighScore;
  final bool hasShield;
  final int goldenShieldHp;
  final int goldenShieldMaxHp;
  final double rapidFireRemaining;
  final double tripleShotRemaining;
  final double redRotateRemaining;
  final bool hasGoldenRotate;
  final ShipSkin selectedSkin;
  final SpaceTerrain selectedTerrain;
  final double? bossHealthFraction;
  final String? bossName;
  final String? waveBannerText;

  bool get overdriveReady => overdriveCharge >= 1.0;
  bool get hasGoldenShield => goldenShieldHp > 0 && goldenShieldMaxHp > 0;
  double get goldenShieldFraction =>
      goldenShieldMaxHp > 0 ? (goldenShieldHp / goldenShieldMaxHp).clamp(0.0, 1.0) : 0.0;

  HudSnapshot copyWith({
    int? score,
    int? highScore,
    int? bestWave,
    int? wave,
    int? lives,
    int? maxLives,
    int? enemiesDefeated,
    int? combo,
    double? overdriveCharge,
    int? nukeCount,
    bool? isNewHighScore,
    bool? hasShield,
    int? goldenShieldHp,
    int? goldenShieldMaxHp,
    double? rapidFireRemaining,
    double? tripleShotRemaining,
    double? redRotateRemaining,
    bool? hasGoldenRotate,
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
      overdriveCharge: overdriveCharge ?? this.overdriveCharge,
      nukeCount: nukeCount ?? this.nukeCount,
      isNewHighScore: isNewHighScore ?? this.isNewHighScore,
      hasShield: hasShield ?? this.hasShield,
      goldenShieldHp: goldenShieldHp ?? this.goldenShieldHp,
      goldenShieldMaxHp: goldenShieldMaxHp ?? this.goldenShieldMaxHp,
      rapidFireRemaining: rapidFireRemaining ?? this.rapidFireRemaining,
      tripleShotRemaining: tripleShotRemaining ?? this.tripleShotRemaining,
      redRotateRemaining: redRotateRemaining ?? this.redRotateRemaining,
      hasGoldenRotate: hasGoldenRotate ?? this.hasGoldenRotate,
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
