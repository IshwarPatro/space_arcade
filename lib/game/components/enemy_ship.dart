import 'dart:math';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../../models/game_state.dart';
import '../pixel_art.dart';
import '../space_arcade_game.dart';
import 'bullet.dart';

class EnemyShip extends PositionComponent
    with HasGameReference<SpaceArcadeGame>, CollisionCallbacks {
  EnemyShip({
    required Vector2 position,
    required this.type,
    required this.wave,
    this.bossVariant = BossVariant.dreadnought,
  }) : super(
          position: position,
          size: _sizeForType(type),
          anchor: Anchor.center,
        ) {
    maxHp = _hpForType(type, wave);
    hp = maxHp;
    scoreValue = _scoreForType(type, wave);
    _baseX = position.x;
    _sentinelShield = type == EnemyType.sentinel ? 2 : 0;
  }

  final EnemyType type;
  final int wave;
  final BossVariant bossVariant;
  late final int maxHp;
  late int hp;
  late final int scoreValue;

  int _sentinelShield = 0;
  int _cthulhuAttackIndex = 0;
  bool _cthulhu30PercentTriggered = false;
  double _baseX = 0;
  double _time = 0;
  double _fireTimer = 1.0;
  double _hitFlash = 0;
  double _bossDirection = 1;

  static int cthulhuTierForWave(int wave) => wave <= 1 ? 0 : wave ~/ 10;

  static int cthulhuHpForWave(int wave) {
    final tier = cthulhuTierForWave(wave).clamp(0, 6);
    return 24 * (1 << tier);
  }

  static Vector2 _sizeForType(EnemyType type) {
    return switch (type) {
      EnemyType.scout => Vector2(44, 34),
      EnemyType.striker => Vector2(46, 38),
      EnemyType.heavy => Vector2(56, 44),
      EnemyType.sniper => Vector2(44, 40),
      EnemyType.kamikaze => Vector2(36, 36),
      EnemyType.jellyfish => Vector2(46, 42),
      EnemyType.bomber => Vector2(54, 40),
      EnemyType.sentinel => Vector2(54, 46),
      EnemyType.cthulhu => Vector2(126, 96),
      EnemyType.seraphGod => Vector2(150, 102),
      EnemyType.boss => Vector2(144, 92),
    };
  }

  static int _hpForType(EnemyType type, int wave) {
    final scale = (wave - 1) ~/ 2;
    return switch (type) {
      EnemyType.scout => 1 + (wave >= 5 ? 1 : 0),
      EnemyType.striker => 2 + scale,
      EnemyType.heavy => 5 + scale * 2,
      EnemyType.sniper => 2 + scale,
      EnemyType.kamikaze => 1 + (wave >= 4 ? 1 : 0),
      EnemyType.jellyfish => 3 + scale,
      EnemyType.bomber => 4 + scale * 2,
      EnemyType.sentinel => 4 + scale * 2,
      EnemyType.cthulhu => cthulhuHpForWave(wave),
      EnemyType.seraphGod => 32 + wave * 10,
      EnemyType.boss => 42 + wave * 12,
    };
  }

  static int _scoreForType(EnemyType type, int wave) {
    return switch (type) {
      EnemyType.scout => 100,
      EnemyType.striker => 175,
      EnemyType.heavy => 300,
      EnemyType.sniper => 225,
      EnemyType.kamikaze => 150,
      EnemyType.jellyfish => 250,
      EnemyType.bomber => 275,
      EnemyType.sentinel => 350,
      EnemyType.cthulhu => 800 * (1 << cthulhuTierForWave(wave).clamp(0, 5)),
      EnemyType.seraphGod => 1400 + wave * 220,
      EnemyType.boss => 1500 + wave * 250,
    };
  }

  Color get accentColor {
    return switch (type) {
      EnemyType.scout => const Color(0xFFFF2A6D),
      EnemyType.striker => const Color(0xFFC77DFF),
      EnemyType.heavy => const Color(0xFFFF9F1C),
      EnemyType.sniper => const Color(0xFF39FF14),
      EnemyType.kamikaze => const Color(0xFFFF6B00),
      EnemyType.jellyfish => const Color(0xFF00F5D4),
      EnemyType.bomber => const Color(0xFF38BDF8),
      EnemyType.sentinel => const Color(0xFFFFBE0B),
      EnemyType.cthulhu => const Color(0xFF10B981),
      EnemyType.seraphGod => const Color(0xFF00D4FF),
      EnemyType.boss => bossVariant.color,
    };
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    add(RectangleHitbox.relative(Vector2(0.8, 0.8), parentSize: size));

    _fireTimer = switch (type) {
      EnemyType.scout => 999,
      EnemyType.kamikaze => 999,
      EnemyType.striker => 1.2,
      EnemyType.sniper => 1.0,
      EnemyType.heavy => 1.4,
      EnemyType.jellyfish => 1.5,
      EnemyType.bomber => 1.6,
      EnemyType.sentinel => 1.3,
      EnemyType.cthulhu => cthulhuTierForWave(wave) == 0 ? 1.7 : 1.15,
      EnemyType.seraphGod => 1.4,
      EnemyType.boss => 1.1,
    };

    if (type == EnemyType.boss) {
      game.updateBossHealth(
        1.0,
        '${bossVariant.title} MK-${(wave / 3).ceil()}',
      );
    } else if (type == EnemyType.cthulhu) {
      final tier = cthulhuTierForWave(wave);
      final title = tier == 0 ? 'CTHULHU (AWAKENING)' : 'CTHULHU TIER $tier';
      game.updateBossHealth(1.0, title);
    } else if (type == EnemyType.seraphGod) {
      game.updateBossHealth(1.0, 'SERAPHIM GOD');
    }
  }

  void _checkCthulhuThreshold() {
    if (type == EnemyType.cthulhu &&
        !_cthulhu30PercentTriggered &&
        hp <= maxHp * 0.30) {
      _cthulhu30PercentTriggered = true;
      game.onCthulhuReached30Percent();
    }
  }

  void applyDirectDamage(int amount) {
    _hitFlash = 0.08;
    if (_sentinelShield > 0) {
      _sentinelShield = max(0, _sentinelShield - amount);
      return;
    }
    hp -= amount;
    if (type == EnemyType.boss ||
        type == EnemyType.cthulhu ||
        type == EnemyType.seraphGod) {
      game.updateBossHealth((hp / maxHp).clamp(0.0, 1.0));
      _checkCthulhuThreshold();
    }
    if (hp <= 0) {
      game.onEnemyDestroyed(this);
      removeFromParent();
    }
  }

  /// Consumes [fraction] (e.g. 0.50) of the enemy's remaining HP.
  int applyPercentRemainingDamage(double fraction) {
    final dmg = max(1, (hp * fraction).ceil());
    hp = max(0, hp - dmg);
    _hitFlash = 0.18;
    if (type == EnemyType.boss ||
        type == EnemyType.cthulhu ||
        type == EnemyType.seraphGod) {
      game.updateBossHealth((hp / maxHp).clamp(0.0, 1.0));
      _checkCthulhuThreshold();
    }
    if (hp <= 0) {
      game.onEnemyDestroyed(this);
      removeFromParent();
    }
    return dmg;
  }

  void applyNovaDamage(int amount) {
    if (type == EnemyType.boss ||
        type == EnemyType.cthulhu ||
        type == EnemyType.seraphGod) {
      hp = max(1, hp - amount);
      _hitFlash = 0.14;
      game.updateBossHealth((hp / maxHp).clamp(0.0, 1.0));
      _checkCthulhuThreshold();
      return;
    }
    hp -= amount;
    _hitFlash = 0.14;
    if (hp <= 0) {
      game.onEnemyDestroyed(this);
      removeFromParent();
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    _time += dt;

    if (_hitFlash > 0) {
      _hitFlash = max(0, _hitFlash - dt);
    }

    if (game.phase != GamePhase.playing) return;

    final speedBoost = 1.0 + (wave - 1) * 0.06;

    switch (type) {
      case EnemyType.scout:
        position.y += 175 * speedBoost * dt;

      case EnemyType.striker:
        position.y += 125 * speedBoost * dt;
        position.x = (_baseX + sin(_time * 3.4) * 68)
            .clamp(size.x / 2, game.size.x - size.x / 2);

      case EnemyType.heavy:
        position.y += 78 * speedBoost * dt;

      case EnemyType.sniper:
        final hoverY = game.size.y * 0.24;
        if (_time < 5.0 && position.y < hoverY) {
          position.y += 135 * dt;
        } else if (_time >= 5.0) {
          position.y += 145 * speedBoost * dt;
        } else {
          position.x = (_baseX + sin(_time * 2.0) * 38)
              .clamp(size.x / 2, game.size.x - size.x / 2);
        }

      case EnemyType.kamikaze:
        final targetX = game.playerPosition.x;
        final dx = (targetX - position.x).clamp(-130.0, 130.0);
        position.x = (position.x + dx * 1.45 * dt)
            .clamp(size.x / 2, game.size.x - size.x / 2);
        position.y += 235 * speedBoost * dt;

      case EnemyType.jellyfish:
        position.y += (82 + sin(_time * 4.5) * 36) * speedBoost * dt;
        position.x = (_baseX + cos(_time * 2.2) * 52)
            .clamp(size.x / 2, game.size.x - size.x / 2);

      case EnemyType.bomber:
        position.y += 88 * speedBoost * dt;
        position.x = (_baseX + sin(_time * 1.8) * 95)
            .clamp(size.x / 2, game.size.x - size.x / 2);

      case EnemyType.sentinel:
        position.y += 72 * speedBoost * dt;
        position.x = (_baseX + sin(_time * 2.6) * 44)
            .clamp(size.x / 2, game.size.x - size.x / 2);

      case EnemyType.cthulhu:
      case EnemyType.seraphGod:
      case EnemyType.boss:
        _updateBoss(dt);
    }

    if (type != EnemyType.scout &&
        type != EnemyType.kamikaze &&
        position.y > 20) {
      _fireTimer -= dt;
      if (_fireTimer <= 0) {
        _fireWeapon();
      }
    }

    if (type != EnemyType.boss &&
        type != EnemyType.cthulhu &&
        type != EnemyType.seraphGod &&
        position.y > game.size.y + size.y) {
      removeFromParent();
    }
  }

  void _updateBoss(double dt) {
    const targetY = 196.0;
    if (position.y < targetY) {
      position.y = min(targetY, position.y + 95 * dt);
      return;
    }

    final enraged = hp < maxHp * 0.5;
    final horizontalSpeed = enraged ? 135.0 : 88.0;
    position.x += _bossDirection * horizontalSpeed * dt;
    position.y = targetY + sin(_time * 2.2) * 14;

    final margin = size.x / 2 + 12;
    if (position.x <= margin) {
      position.x = margin;
      _bossDirection = 1;
    } else if (position.x >= game.size.x - margin) {
      position.x = game.size.x - margin;
      _bossDirection = -1;
    }
  }

  Vector2 _aimDirectionToPlayer({double speed = 290}) {
    final diff = game.playerPosition - position;
    if (diff.length2 < 1) return Vector2(0, speed);
    return diff.normalized() * speed;
  }

  void _fireWeapon() {
    switch (type) {
      case EnemyType.scout:
      case EnemyType.kamikaze:
        return;

      case EnemyType.striker:
        _fireTimer = 1.85;
        game.add(
          EnemyBullet(
            position: position + Vector2(0, size.y / 2),
            velocity: Vector2(0, 270),
            color: accentColor,
          ),
        );

      case EnemyType.sniper:
        _fireTimer = 1.55;
        game.add(
          EnemyBullet(
            position: position + Vector2(0, size.y * 0.45),
            velocity: _aimDirectionToPlayer(speed: 330),
            color: accentColor,
          ),
        );

      case EnemyType.heavy:
        _fireTimer = 1.65;
        for (final dx in [-14.0, 14.0]) {
          game.add(
            EnemyBullet(
              position: position + Vector2(dx, size.y / 2),
              velocity: Vector2(dx * 2.4, 245),
              color: accentColor,
            ),
          );
        }

      case EnemyType.jellyfish:
        _fireTimer = 2.0;
        const speed = 210.0;
        for (final angle in [pi * 0.25, pi * 0.75, pi * 1.25, pi * 1.75]) {
          game.add(
            EnemyBullet(
              position: position.clone(),
              velocity: Vector2(cos(angle) * speed, sin(angle) * speed),
              color: accentColor,
            ),
          );
        }

      case EnemyType.bomber:
        _fireTimer = 1.9;
        game.add(
          EnemyBullet(
            position: position + Vector2(0, size.y * 0.45),
            velocity: Vector2(0, 58),
            color: const Color(0xFFFF2A6D),
            isMine: true,
            lifeSeconds: 5.5,
          ),
        );

      case EnemyType.sentinel:
        _fireTimer = 1.5;
        for (final dx in [-16.0, 16.0]) {
          game.add(
            EnemyBullet(
              position: position + Vector2(dx, size.y * 0.45),
              velocity: Vector2(0, 295),
              color: accentColor,
            ),
          );
        }

      case EnemyType.cthulhu:
        _fireCthulhuAttack();

      case EnemyType.seraphGod:
        // Telegraphed Blue Sonic Blast aimed at player's current X lane
        final enraged = hp < maxHp * 0.5;
        _fireTimer = enraged ? 2.1 : 2.65;
        final targetX = game.playerPosition.x.clamp(36.0, game.size.x - 36.0);
        game.add(
          SonicBlastBeam(
            laneX: targetX,
            originY: position.y + 12,
            beamWidth: enraged ? 62.0 : 52.0,
          ),
        );

      case EnemyType.boss:
        _fireBossVariantAttack();
    }
  }

  /// Each shuffled BossVariant uses its own distinct signature attack style.
  void _fireBossVariantAttack() {
    final enraged = hp < maxHp * 0.5;

    switch (bossVariant) {
      case BossVariant.dreadnought:
        // Sweeping Fan Spread
        _fireTimer = enraged ? 0.85 : 1.15;
        final count = enraged ? 5 : 3;
        final half = (count - 1) / 2;
        for (var i = 0; i < count; i++) {
          final spread = (i - half) * 0.24;
          const speed = 265.0;
          game.add(
            EnemyBullet(
              position: position + Vector2((i - half) * 18, size.y * 0.42),
              velocity: Vector2(sin(spread) * speed, cos(spread) * speed),
              color: accentColor,
            ),
          );
        }

      case BossVariant.solarLeviathan:
        // Aimed Solar Tri-Volley locked onto player
        _fireTimer = enraged ? 0.82 : 1.15;
        final speed = enraged ? 330.0 : 285.0;
        final aim = _aimDirectionToPlayer(speed: speed);
        final baseAngle = atan2(aim.x, aim.y);
        for (final offset in [-0.15, 0.0, 0.15]) {
          final a = baseAngle + offset;
          game.add(
            EnemyBullet(
              position: position + Vector2(0, size.y * 0.35),
              velocity: Vector2(sin(a) * speed, cos(a) * speed),
              color: accentColor,
            ),
          );
        }

      case BossVariant.voidWeaver:
        // Expanding 360-degree Radial Void Ring
        _fireTimer = enraged ? 1.05 : 1.35;
        final spokes = enraged ? 10 : 8;
        final shift = _time * 0.5;
        for (var i = 0; i < spokes; i++) {
          final angle = (i / spokes) * pi * 2 + shift;
          const speed = 220.0;
          game.add(
            EnemyBullet(
              position: position.clone(),
              velocity: Vector2(cos(angle) * speed, sin(angle) * speed),
              color: accentColor,
            ),
          );
        }

      case BossVariant.cyberHydra:
        // Twin Rapid Curtain + Drifting Plasma Mine
        _fireTimer = enraged ? 0.95 : 1.25;
        for (final dx in [-36.0, 36.0]) {
          game.add(
            EnemyBullet(
              position: position + Vector2(dx, size.y * 0.42),
              velocity: Vector2(0, 290),
              color: accentColor,
            ),
          );
        }
        game.add(
          EnemyBullet(
            position: position + Vector2(0, size.y * 0.45),
            velocity: Vector2(0, 75),
            color: const Color(0xFFFF2A6D),
            isMine: true,
            lifeSeconds: 5.0,
          ),
        );
    }
  }

  void _fireCthulhuAttack() {
    final tier = cthulhuTierForWave(wave);
    final unlockedCount = (tier + 1).clamp(1, 4);
    final pattern = _cthulhuAttackIndex % unlockedCount;
    _cthulhuAttackIndex++;

    switch (pattern) {
      case 0:
        // Tier 0 (Initial weak Cthulhu): slow single tentacle bolt
        _fireTimer = tier == 0 ? 1.85 : 1.25;
        game.add(
          EnemyBullet(
            position: position + Vector2(0, size.y * 0.44),
            velocity: Vector2(0, tier == 0 ? 195 : 255),
            color: const Color(0xFF10B981),
          ),
        );

      case 1:
        // Tier 1 (Wave 10+): Twin Tentacle Cross-Swipe
        _fireTimer = 1.2;
        for (final spread in [-0.26, 0.26]) {
          game.add(
            EnemyBullet(
              position: position + Vector2(spread * 90, size.y * 0.42),
              velocity: Vector2(sin(spread) * 265, cos(spread) * 265),
              color: const Color(0xFF00F5D4),
            ),
          );
        }

      case 2:
        // Tier 2 (Wave 20+): Aimed Eldritch Eye Volley
        _fireTimer = 1.15;
        final aim = _aimDirectionToPlayer(speed: 300);
        final baseAngle = atan2(aim.x, aim.y);
        for (final off in [-0.14, 0.0, 0.14]) {
          final a = baseAngle + off;
          game.add(
            EnemyBullet(
              position: position + Vector2(0, size.y * 0.2),
              velocity: Vector2(sin(a) * 300, cos(a) * 300),
              color: const Color(0xFFFF2A6D),
            ),
          );
        }

      case 3:
        // Tier 3+ (Wave 30+): 8-Way Abyssal Tentacle Ring
        _fireTimer = 1.35;
        const spokes = 8;
        for (var i = 0; i < spokes; i++) {
          final angle = (i / spokes) * pi * 2 + _time * 0.4;
          game.add(
            EnemyBullet(
              position: position.clone(),
              velocity: Vector2(cos(angle) * 225, sin(angle) * 225),
              color: const Color(0xFFFFBE0B),
            ),
          );
        }
    }
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);
    if (other is PlayerBullet) {
      other.removeFromParent();
      _hitFlash = 0.07;

      if (_sentinelShield > 0) {
        _sentinelShield = max(0, _sentinelShield - other.damage);
        return;
      }

      hp -= other.damage;
      if (type == EnemyType.boss ||
          type == EnemyType.cthulhu ||
          type == EnemyType.seraphGod) {
        game.updateBossHealth((hp / maxHp).clamp(0.0, 1.0));
        _checkCthulhuThreshold();
      }

      if (hp <= 0) {
        game.onEnemyDestroyed(this);
        removeFromParent();
      }
    }
  }

  void destroyFromCollision() {
    game.spawnExplosion(
      position.clone(),
      color: accentColor,
      radius: size.x * 0.65,
    );
    removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    final center = Offset(size.x / 2, size.y / 2);
    final flash = _hitFlash > 0 ? Colors.white : null;

    switch (type) {
      case EnemyType.scout:
        final frame = (_time * 4).floor().isEven
            ? PixelSprites.scoutFrameA
            : PixelSprites.scoutFrameB;
        drawPixelSprite(
          canvas,
          rows: frame,
          palette: const {
            'R': Color(0xFFFF2A6D),
            'W': Color(0xFFFFFFFF),
          },
          pixelSize: 4,
          center: center,
          overrideColor: flash,
        );

      case EnemyType.striker:
        drawPixelSprite(
          canvas,
          rows: PixelSprites.striker,
          palette: const {
            'P': Color(0xFFC77DFF),
            'W': Color(0xFFFFFFFF),
            'Y': Color(0xFFFFBE0B),
          },
          pixelSize: 4,
          center: center,
          overrideColor: flash,
        );

      case EnemyType.heavy:
        drawPixelSprite(
          canvas,
          rows: PixelSprites.heavy,
          palette: const {
            'A': Color(0xFFFF9F1C),
            'D': Color(0xFF7C2D12),
            'Y': Color(0xFFFFF3B0),
            'R': Color(0xFFFF2A6D),
          },
          pixelSize: 4.2,
          center: center,
          overrideColor: flash,
        );

      case EnemyType.sniper:
        drawPixelSprite(
          canvas,
          rows: PixelSprites.sniperDrone,
          palette: const {
            'G': Color(0xFF39FF14),
            'D': Color(0xFF14532D),
            'W': Color(0xFFFFFFFF),
            'C': Color(0xFF00F5D4),
          },
          pixelSize: 4,
          center: center,
          overrideColor: flash,
        );

      case EnemyType.kamikaze:
        final frame = (_time * 10).floor().isEven
            ? PixelSprites.kamikazeA
            : PixelSprites.kamikazeB;
        drawPixelSprite(
          canvas,
          rows: frame,
          palette: const {
            'R': Color(0xFFFF2A6D),
            'Y': Color(0xFFFFBE0B),
            'W': Color(0xFFFFFFFF),
          },
          pixelSize: 4,
          center: center,
          overrideColor: flash,
        );

      case EnemyType.jellyfish:
        final frame = (_time * 5).floor().isEven
            ? PixelSprites.jellyfishA
            : PixelSprites.jellyfishB;
        drawPixelSprite(
          canvas,
          rows: frame,
          palette: const {
            'C': Color(0xFF00F5D4),
            'P': Color(0xFFFF006E),
            'W': Color(0xFFFFFFFF),
          },
          pixelSize: 4,
          center: center,
          overrideColor: flash,
        );

      case EnemyType.bomber:
        drawPixelSprite(
          canvas,
          rows: PixelSprites.plasmaBomber,
          palette: const {
            'B': Color(0xFF38BDF8),
            'D': Color(0xFF0F172A),
            'Y': Color(0xFFFFBE0B),
            'R': Color(0xFFFF2A6D),
          },
          pixelSize: 4,
          center: center,
          overrideColor: flash,
        );

      case EnemyType.sentinel:
        drawPixelSprite(
          canvas,
          rows: PixelSprites.shieldSentinel,
          palette: const {
            'G': Color(0xFFFFBE0B),
            'D': Color(0xFF1E293B),
            'C': Color(0xFF00F5D4),
            'd': Color(0xFF00F5D4),
            'W': Color(0xFFFFFFFF),
          },
          pixelSize: 4,
          center: center,
          overrideColor: flash,
        );
        if (_sentinelShield > 0) {
          canvas.drawRect(
            Rect.fromLTWH(2, size.y - 3, size.x - 4, 4),
            Paint()
              ..color = const Color(0xFF00F5D4)
              ..isAntiAlias = false,
          );
        }

      case EnemyType.cthulhu:
        final frame = (_time * 4.5).floor().isEven
            ? PixelSprites.cthulhuA
            : PixelSprites.cthulhuB;
        final lowHp = hp <= maxHp * 0.30;
        drawPixelSprite(
          canvas,
          rows: frame,
          palette: {
            'G': const Color(0xFF059669),
            'T': const Color(0xFF10B981),
            'W': const Color(0xFF065F46),
            'D': const Color(0xFF064E3B),
            'E': lowHp ? const Color(0xFFFFBE0B) : const Color(0xFFFF2A6D),
            'R': lowHp ? const Color(0xFFFFFFFF) : const Color(0xFFFF006E),
          },
          pixelSize: 6,
          center: center,
          overrideColor: flash,
        );

      case EnemyType.seraphGod:
        final frame = (_time * 6).floor().isEven
            ? PixelSprites.seraphGodA
            : PixelSprites.seraphGodB;
        drawPixelSprite(
          canvas,
          rows: frame,
          palette: const {
            'W': Color(0xFFF8FAFC),
            'G': Color(0xFFFFD700),
            'B': Color(0xFF00B4FF),
            'C': Color(0xFF00F5D4),
          },
          pixelSize: 6,
          center: center,
          overrideColor: flash,
        );

      case EnemyType.boss:
        final enraged = hp < maxHp * 0.5;
        final pulse = (_time * 6).floor().isEven;
        final hullDark = switch (bossVariant) {
          BossVariant.dreadnought => const Color(0xFF2B1055),
          BossVariant.solarLeviathan => const Color(0xFF451A03),
          BossVariant.voidWeaver => const Color(0xFF1E1B4B),
          BossVariant.cyberHydra => const Color(0xFF052E16),
        };
        final coreColor = enraged
            ? (pulse ? const Color(0xFFFFBE0B) : const Color(0xFFFF2A6D))
            : const Color(0xFF00F5D4);
        drawPixelSprite(
          canvas,
          rows: PixelSprites.boss,
          palette: {
            'M': enraged ? const Color(0xFFFF2A6D) : bossVariant.color,
            'D': hullDark,
            'C': coreColor,
            'c': coreColor,
            'W': const Color(0xFFFFFFFF),
            'R': const Color(0xFFFFBE0B),
          },
          pixelSize: 6,
          center: center,
          overrideColor: flash,
        );
    }
  }
}
