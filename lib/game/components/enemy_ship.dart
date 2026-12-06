import 'dart:math';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../../models/game_state.dart';
import '../../services/boss_manifest.dart';
import '../pixel_art.dart';
import '../space_arcade_game.dart';
import 'bullet.dart';

class EnemyShip extends PositionComponent
    with HasGameReference<SpaceArcadeGame>, CollisionCallbacks {
  EnemyShip({
    required Vector2 position,
    required this.type,
    required this.wave,
    this.customBoss,
  }) : super(
          position: position,
          size: customBoss != null ? Vector2(148, 148) : _sizeForType(type),
          anchor: Anchor.center,
        ) {
    maxHp = _hpForType(type, wave);
    hp = maxHp;
    scoreValue = _scoreForType(type, wave);
    _baseX = position.x;
  }

  final EnemyType type;
  final int wave;
  final CustomBossConfig? customBoss;
  late final int maxHp;
  late int hp;
  late final int scoreValue;

  SpriteAnimationComponent? _customBossSprite;
  double _baseX = 0;
  double _time = 0;
  double _fireTimer = 1.0;
  double _hitFlash = 0;
  double _bossDirection = 1;
  int _bossAttackPhase = 0;
  bool _bossEnragedAnnounced = false;

  static Vector2 _sizeForType(EnemyType type) {
    return switch (type) {
      EnemyType.scout => Vector2(44, 34),
      EnemyType.striker => Vector2(46, 38),
      EnemyType.heavy => Vector2(56, 44),
      EnemyType.sniper => Vector2(44, 40),
      EnemyType.kamikaze => Vector2(36, 36),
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
      EnemyType.boss => const Color(0xFFFF006E),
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
      EnemyType.boss => 1.0,
    };

    if (type == EnemyType.boss) {
      final bossLabel =
          customBoss?.name ?? 'DREADNOUGHT MK-${(wave / 3).ceil()}';
      game.updateBossHealth(1.0, bossLabel);

      if (customBoss != null) {
        try {
          final image = await game.images.load(customBoss!.sheet);
          final animation = SpriteAnimation.fromFrameData(
            image,
            SpriteAnimationData.sequenced(
              amount: customBoss!.frames,
              stepTime: customBoss!.stepTime,
              textureSize: Vector2(
                customBoss!.frameWidth,
                customBoss!.frameHeight,
              ),
            ),
          );
          _customBossSprite = SpriteAnimationComponent(
            animation: animation,
            size: size,
            position: Vector2.zero(),
            paint: Paint()
              ..filterQuality = FilterQuality.none
              ..isAntiAlias = false,
          );
          add(_customBossSprite!);
        } catch (_) {
          _customBossSprite = null;
        }
      }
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
        // Hovers near upper third while sniping, then retreats downward after 5s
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
        // Steers toward player's X while diving rapidly
        final targetX = game.playerPosition.x;
        final dx = (targetX - position.x).clamp(-130.0, 130.0);
        position.x = (position.x + dx * 1.45 * dt)
            .clamp(size.x / 2, game.size.x - size.x / 2);
        position.y += 235 * speedBoost * dt;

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

    if (type != EnemyType.boss && position.y > game.size.y + size.y) {
      removeFromParent();
    }
  }

  void _updateBoss(double dt) {
    const targetY = 148.0;
    if (position.y < targetY) {
      position.y = min(targetY, position.y + 95 * dt);
      return;
    }

    final enraged = hp < maxHp * 0.5;
    if (enraged && !_bossEnragedAnnounced) {
      _bossEnragedAnnounced = true;
      game.soundManager.play('vine_boom.mp3', volume: 0.95);
      game.triggerShake(intensity: 7, duration: 0.25);
    }

    final horizontalSpeed = enraged ? 148.0 : 94.0;
    position.x += _bossDirection * horizontalSpeed * dt;
    position.y = targetY + sin(_time * (enraged ? 3.2 : 2.1)) * 16;

    final margin = size.x / 2 + 10;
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

      case EnemyType.boss:
        _fireBossPattern();
    }
  }

  void _fireBossPattern() {
    final enraged = hp < maxHp * 0.5;
    final pattern = _bossAttackPhase % 4;
    _bossAttackPhase++;

    switch (pattern) {
      case 0:
        // Pattern 1: Classic sweeping fan spread
        _fireTimer = enraged ? 0.85 : 1.15;
        final count = enraged ? 7 : 5;
        final half = (count - 1) / 2;
        for (var i = 0; i < count; i++) {
          final spread = (i - half) * 0.21;
          const speed = 265.0;
          game.add(
            EnemyBullet(
              position: position + Vector2((i - half) * 14, size.y * 0.35),
              velocity: Vector2(sin(spread) * speed, cos(spread) * speed),
              color: const Color(0xFFFF006E),
            ),
          );
        }

      case 1:
        // Pattern 2: Aimed Sniper Tri-Volley locked onto player
        _fireTimer = enraged ? 0.8 : 1.1;
        final baseAim = _aimDirectionToPlayer(speed: enraged ? 330 : 285);
        final baseAngle = atan2(baseAim.x, baseAim.y);
        for (final offset in [-0.14, 0.0, 0.14]) {
          final a = baseAngle + offset;
          final speed = enraged ? 330.0 : 285.0;
          game.add(
            EnemyBullet(
              position: position + Vector2(0, size.y * 0.32),
              velocity: Vector2(sin(a) * speed, cos(a) * speed),
              color: const Color(0xFF00F5D4),
            ),
          );
        }

      case 2:
        // Pattern 3: 360-degree Radial Ring Burst
        _fireTimer = enraged ? 1.05 : 1.35;
        final spokes = enraged ? 12 : 8;
        final phaseShift = _time * 0.5;
        for (var i = 0; i < spokes; i++) {
          final angle = (i / spokes) * pi * 2 + phaseShift;
          const speed = 220.0;
          game.add(
            EnemyBullet(
              position: position.clone(),
              velocity: Vector2(cos(angle) * speed, sin(angle) * speed),
              color: const Color(0xFFFFBE0B),
            ),
          );
        }

      case 3:
        // Pattern 4: Twin Side Streams + Escort Minion Drop
        _fireTimer = enraged ? 1.1 : 1.45;
        for (final side in [-1.0, 1.0]) {
          game.add(
            EnemyBullet(
              position: position + Vector2(side * 46, size.y * 0.28),
              velocity: Vector2(side * 32, 290),
              color: const Color(0xFFC77DFF),
            ),
          );
        }
        // Spawn a minion escort when boss is settled
        final escortType = enraged ? EnemyType.kamikaze : EnemyType.scout;
        for (final side in [-1.0, 1.0]) {
          final spawnX = (position.x + side * 66)
              .clamp(36.0, game.size.x - 36.0);
          game.add(
            EnemyShip(
              position: Vector2(spawnX, position.y + 36),
              type: escortType,
              wave: wave,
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
      hp -= other.damage;
      _hitFlash = 0.07;

      if (type == EnemyType.boss) {
        game.updateBossHealth((hp / maxHp).clamp(0.0, 1.0));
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

      case EnemyType.boss:
        final enraged = hp < maxHp * 0.5;
        final pulse = (_time * 6).floor().isEven;

        if (_customBossSprite != null) {
          if (_hitFlash > 0) {
            _customBossSprite!.paint.colorFilter = const ColorFilter.mode(
              Colors.white,
              BlendMode.srcATop,
            );
          } else if (enraged && pulse) {
            _customBossSprite!.paint.colorFilter = ColorFilter.mode(
              const Color(0xFFFF006E).withValues(alpha: 0.28),
              BlendMode.srcATop,
            );
          } else {
            _customBossSprite!.paint.colorFilter = null;
          }
          break;
        }

        final coreColor = enraged
            ? (pulse ? const Color(0xFFFFBE0B) : const Color(0xFFFF2A6D))
            : const Color(0xFF00F5D4);
        drawPixelSprite(
          canvas,
          rows: PixelSprites.boss,
          palette: {
            'M': enraged ? const Color(0xFFFF2A6D) : const Color(0xFFFF006E),
            'D': const Color(0xFF2B1055),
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
