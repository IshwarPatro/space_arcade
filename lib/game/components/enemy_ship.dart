import 'dart:math';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../../models/game_state.dart';
import '../space_arcade_game.dart';
import 'bullet.dart';

class EnemyShip extends PositionComponent
    with HasGameReference<SpaceArcadeGame>, CollisionCallbacks {
  EnemyShip({
    required Vector2 position,
    required this.type,
    required this.wave,
  }) : super(
          position: position,
          size: _sizeForType(type),
          anchor: Anchor.center,
        ) {
    maxHp = _hpForType(type, wave);
    hp = maxHp;
    scoreValue = _scoreForType(type, wave);
    _baseX = position.x;
  }

  final EnemyType type;
  final int wave;
  late final int maxHp;
  late int hp;
  late final int scoreValue;

  double _baseX = 0;
  double _time = 0;
  double _fireTimer = 1.0;
  double _hitFlash = 0;
  double _bossDirection = 1;

  static Vector2 _sizeForType(EnemyType type) {
    return switch (type) {
      EnemyType.scout => Vector2(36, 36),
      EnemyType.striker => Vector2(44, 42),
      EnemyType.heavy => Vector2(56, 52),
      EnemyType.boss => Vector2(138, 92),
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
      EnemyType.scout => const Color(0xFFFF4D6D),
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
      game.updateBossHealth(1.0, 'DREADNOUGHT MK-${(wave / 3).ceil()}');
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

    // Firing logic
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
    const targetY = 128.0;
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

        // Fan spread from boss cannons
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
    canvas.save();
    canvas.translate(size.x / 2, size.y / 2);

    final halfW = size.x / 2;
    final halfH = size.y / 2;
    final primary = _hitFlash > 0 ? Colors.white : accentColor;
    final darkHull = _hitFlash > 0
        ? const Color(0xFFE2E8F0)
        : const Color(0xFF1E1B4B);

    switch (type) {
      case EnemyType.scout:
        final path = Path()
          ..moveTo(0, halfH)
          ..lineTo(halfW, -halfH + 4)
          ..lineTo(0, -halfH + 12)
          ..lineTo(-halfW, -halfH + 4)
          ..close();
        canvas.drawPath(path, Paint()..color = darkHull);
        canvas.drawPath(
          path,
          Paint()
            ..color = primary
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2,
        );
        canvas.drawCircle(const Offset(0, 2), 4.5, Paint()..color = primary);

      case EnemyType.striker:
        final path = Path()
          ..moveTo(0, halfH)
          ..lineTo(halfW, -4)
          ..lineTo(halfW - 8, -halfH)
          ..lineTo(0, -halfH + 10)
          ..lineTo(-halfW + 8, -halfH)
          ..lineTo(-halfW, -4)
          ..close();
        canvas.drawPath(path, Paint()..color = darkHull);
        canvas.drawPath(
          path,
          Paint()
            ..color = primary
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.4,
        );
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(0, 4), width: 10, height: 14),
          Paint()..color = primary,
        );

      case EnemyType.heavy:
        final body = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset.zero,
            width: size.x * 0.85,
            height: size.y * 0.78,
          ),
          const Radius.circular(10),
        );
        canvas.drawRRect(body, Paint()..color = darkHull);
        canvas.drawRRect(
          body,
          Paint()
            ..color = primary
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.8,
        );
        // Twin turrets
        canvas.drawRect(
          Rect.fromLTWH(-18, halfH - 12, 8, 12),
          Paint()..color = primary,
        );
        canvas.drawRect(
          Rect.fromLTWH(10, halfH - 12, 8, 12),
          Paint()..color = primary,
        );
        canvas.drawCircle(Offset.zero, 8, Paint()..color = primary);

      case EnemyType.boss:
        // Massive dreadnought hull
        final hull = Path()
          ..moveTo(0, halfH)
          ..lineTo(halfW * 0.65, halfH - 16)
          ..lineTo(halfW, -8)
          ..lineTo(halfW * 0.78, -halfH)
          ..lineTo(-halfW * 0.78, -halfH)
          ..lineTo(-halfW, -8)
          ..lineTo(-halfW * 0.65, halfH - 16)
          ..close();
        canvas.drawPath(hull, Paint()..color = darkHull);
        canvas.drawPath(
          hull,
          Paint()
            ..color = primary
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3.2,
        );

        // Glowing core reactor
        final coreColor = hp < maxHp * 0.5
            ? const Color(0xFFFFBE0B)
            : primary;
        canvas.drawCircle(
          const Offset(0, 4),
          16,
          Paint()
            ..color = coreColor.withValues(alpha: 0.35)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
        );
        canvas.drawCircle(const Offset(0, 4), 11, Paint()..color = coreColor);
        canvas.drawCircle(const Offset(0, 4), 5, Paint()..color = Colors.white);

        // Wing cannons
        for (final x in [-42.0, -22.0, 22.0, 42.0]) {
          canvas.drawRect(
            Rect.fromLTWH(x - 3, halfH - 22, 6, 16),
            Paint()..color = primary,
          );
        }
    }

    canvas.restore();
  }
}
