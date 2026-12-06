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
          size: customBoss != null ? Vector2(116, 116) : _sizeForType(type),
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

  static Vector2 _sizeForType(EnemyType type) {
    return switch (type) {
      EnemyType.scout => Vector2(44, 34),
      EnemyType.striker => Vector2(46, 38),
      EnemyType.heavy => Vector2(56, 44),
      EnemyType.boss => Vector2(144, 92),
    };
  }

  static int _hpForType(EnemyType type, int wave) {
    final scale = (wave - 1) ~/ 2;
    return switch (type) {
      EnemyType.scout => 1 + (wave >= 5 ? 1 : 0),
      EnemyType.striker => 2 + scale,
      EnemyType.heavy => 5 + scale * 2,
      EnemyType.boss => 38 + wave * 12,
    };
  }

  static int _scoreForType(EnemyType type, int wave) {
    return switch (type) {
      EnemyType.scout => 100,
      EnemyType.striker => 175,
      EnemyType.heavy => 300,
      EnemyType.boss => 1500 + wave * 250,
    };
  }

  Color get accentColor {
    return switch (type) {
      EnemyType.scout => const Color(0xFFFF2A6D),
      EnemyType.striker => const Color(0xFFC77DFF),
      EnemyType.heavy => const Color(0xFFFF9F1C),
      EnemyType.boss => const Color(0xFFFF006E),
    };
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    add(RectangleHitbox.relative(Vector2(0.82, 0.82), parentSize: size));

    _fireTimer = switch (type) {
      EnemyType.scout => 999,
      EnemyType.striker => 1.2,
      EnemyType.heavy => 1.4,
      EnemyType.boss => 1.1,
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
            size: size - Vector2.all(10),
            position: Vector2.all(5),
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

      case EnemyType.boss:
        _updateBoss(dt);
    }

    if (type != EnemyType.scout && position.y > 20) {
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
    const targetY = 136.0;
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

  void _fireWeapon() {
    switch (type) {
      case EnemyType.scout:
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
        final enraged = hp < maxHp * 0.5;
        _fireTimer = enraged ? 0.82 : 1.15;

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

      case EnemyType.boss:
        final enraged = hp < maxHp * 0.5;
        final pulse = (_time * 6).floor().isEven;

        if (_customBossSprite != null) {
          final frameColor = _hitFlash > 0
              ? Colors.white
              : (enraged
                  ? (pulse ? const Color(0xFFFFBE0B) : const Color(0xFFFF2A6D))
                  : const Color(0xFFFF006E));
          // Retro neon arcade boss frame around the animated pixel GIF sprite
          canvas.drawRect(
            Rect.fromLTWH(0, 0, size.x, size.y),
            Paint()
              ..color = frameColor
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3.5
              ..isAntiAlias = false,
          );
          if (_hitFlash > 0) {
            canvas.drawRect(
              Rect.fromLTWH(3, 3, size.x - 6, size.y - 6),
              Paint()..color = Colors.white.withValues(alpha: 0.45),
            );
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
