import 'dart:math';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../../models/game_state.dart';
import '../space_arcade_game.dart';
import 'enemy_ship.dart';

class PlayerBullet extends PositionComponent
    with HasGameReference<SpaceArcadeGame>, CollisionCallbacks {
  PlayerBullet({
    required Vector2 position,
    Vector2? velocity,
    this.damage = 1,
    this.color = const Color(0xFF00F5D4),
    Vector2? size,
  })  : velocity = velocity ?? Vector2(0, -640),
        super(
          position: position,
          size: size ?? Vector2(6, 16),
          anchor: Anchor.center,
        );

  final Vector2 velocity;
  final int damage;
  final Color color;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    angle = atan2(velocity.y, velocity.x) + pi / 2;
    add(RectangleHitbox());
  }

  @override
  void update(double dt) {
    super.update(dt);
    position += velocity * dt;
    if (position.y < -30 ||
        position.y > game.size.y + 30 ||
        position.x < -30 ||
        position.x > game.size.x + 30) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    final outer = Paint()
      ..color = color
      ..isAntiAlias = false;
    final core = Paint()
      ..color = Colors.white
      ..isAntiAlias = false;

    canvas.drawRect(Rect.fromLTWH(0, 2, size.x, size.y - 4), outer);
    canvas.drawRect(Rect.fromLTWH(1.5, 0, size.x - 3, size.y), outer);
    canvas.drawRect(Rect.fromLTWH(2, 3, size.x - 4, size.y - 6), core);
  }
}

/// Homing Nuke Missile that locks onto the active Boss (consuming 50% of its
/// remaining HP on impact) or detonates on the nearest enemy if no boss is live.
class NukeMissile extends PositionComponent
    with HasGameReference<SpaceArcadeGame>, CollisionCallbacks {
  NukeMissile({required Vector2 position})
      : super(
          position: position,
          size: Vector2(16, 28),
          anchor: Anchor.center,
        );

  final Vector2 _velocity = Vector2(0, -420);
  double _time = 0;
  bool _detonated = false;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    add(RectangleHitbox());
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (_detonated) return;
    _time += dt;

    // Prioritize active Boss (Dreadnought or Cthulhu), else nearest enemy
    final EnemyShip? boss = game.findActiveBoss();
    final Vector2? targetPos =
        boss?.position ?? game.findNearestEnemyPosition(position);

    const speed = 470.0;
    if (targetPos != null) {
      final toTarget = targetPos - position;
      if (toTarget.length < 36) {
        if (boss != null && boss.isMounted) {
          _detonateOnBoss(boss);
        } else {
          _detonateArea();
        }
        return;
      }
      final desired = toTarget.normalized() * speed;
      _velocity.lerp(desired, (dt * 12.0).clamp(0.0, 1.0));
      _velocity.normalize();
      _velocity.scale(speed);
    }

    position += _velocity * dt;
    angle = atan2(_velocity.y, _velocity.x) + pi / 2;

    if (position.y < -40 ||
        position.x < -40 ||
        position.x > game.size.x + 40) {
      removeFromParent();
    }
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);
    if (_detonated) return;

    if (other is EnemyShip) {
      if (other.type == EnemyType.boss ||
          other.type == EnemyType.cthulhu ||
          other.type == EnemyType.seraphGod) {
        _detonateOnBoss(other);
      } else if (game.findActiveBoss() == null) {
        _detonateArea();
      }
    }
  }

  void _detonateOnBoss(EnemyShip boss) {
    if (_detonated) return;
    _detonated = true;
    boss.applyPercentRemainingDamage(0.50);
    game.onNukeDetonated(boss.position.clone(), hitBoss: true);
    removeFromParent();
  }

  void _detonateArea() {
    if (_detonated) return;
    _detonated = true;
    game.onNukeDetonated(position.clone(), hitBoss: false);
    removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    final flash = (_time * 16).floor().isEven;
    final body = Paint()
      ..color = const Color(0xFFFF4D00)
      ..isAntiAlias = false;
    final tip = Paint()
      ..color = flash ? const Color(0xFFFFBE0B) : Colors.white
      ..isAntiAlias = false;
    final fins = Paint()
      ..color = const Color(0xFFFF006E)
      ..isAntiAlias = false;

    // Pixel warhead nose
    canvas.drawRect(const Rect.fromLTWH(5, 0, 6, 6), tip);
    // Missile fuselage
    canvas.drawRect(const Rect.fromLTWH(3, 6, 10, 14), body);
    // Stripe
    canvas.drawRect(const Rect.fromLTWH(3, 11, 10, 3), tip);
    // Side fins
    canvas.drawRect(const Rect.fromLTWH(0, 15, 3, 7), fins);
    canvas.drawRect(const Rect.fromLTWH(13, 15, 3, 7), fins);
    // Thruster exhaust
    canvas.drawRect(
      Rect.fromLTWH(5, 20, 6, flash ? 8 : 5),
      Paint()
        ..color = const Color(0xFFFFBE0B)
        ..isAntiAlias = false,
    );
  }
}

class EnemyBullet extends PositionComponent
    with HasGameReference<SpaceArcadeGame>, CollisionCallbacks {
  EnemyBullet({
    required Vector2 position,
    required this.velocity,
    this.color = const Color(0xFFFF2A6D),
    this.isMine = false,
    this.lifeSeconds,
  }) : super(
          position: position,
          size: isMine ? Vector2.all(16) : Vector2.all(10),
          anchor: Anchor.center,
        );

  final Vector2 velocity;
  final Color color;
  final bool isMine;
  final double? lifeSeconds;
  double _elapsed = 0;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    add(RectangleHitbox());
  }

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;
    if (lifeSeconds != null && _elapsed >= lifeSeconds!) {
      removeFromParent();
      return;
    }

    position += velocity * dt;
    if (position.y > game.size.y + 30 ||
        position.y < -30 ||
        position.x < -30 ||
        position.x > game.size.x + 30) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    final outer = Paint()
      ..color = color
      ..isAntiAlias = false;
    final core = Paint()
      ..color = Colors.white
      ..isAntiAlias = false;

    if (isMine) {
      final pulse = (_elapsed * 8).floor().isEven;
      final mineColor = pulse ? color : const Color(0xFFFFBE0B);
      final p = Paint()
        ..color = mineColor
        ..isAntiAlias = false;
      canvas.drawRect(Rect.fromLTWH(4, 4, size.x - 8, size.y - 8), p);
      canvas.drawRect(Rect.fromLTWH(size.x / 2 - 1.5, 0, 3, size.y), p);
      canvas.drawRect(Rect.fromLTWH(0, size.y / 2 - 1.5, size.x, 3), p);
      canvas.drawRect(Rect.fromLTWH(6, 6, size.x - 12, size.y - 12), core);
      return;
    }

    canvas.drawRect(Rect.fromLTWH(2, 0, size.x - 4, size.y), outer);
    canvas.drawRect(Rect.fromLTWH(0, 2, size.x, size.y - 4), outer);
    canvas.drawRect(Rect.fromLTWH(3, 3, size.x - 6, size.y - 6), core);
  }
}

/// Telegraphed Blue Sonic Blast fired by the 1-Eye 10-Wings God Monster.
/// Phase 1 (1.15s): Flashing blue warning lane so the player can dodge.
/// Phase 2 (0.55s): Blazing electric-blue sonic blast with shockwave bands.
class SonicBlastBeam extends PositionComponent
    with HasGameReference<SpaceArcadeGame> {
  SonicBlastBeam({
    required this.laneX,
    required this.originY,
    this.beamWidth = 54.0,
  }) : super(position: Vector2(laneX, originY), priority: 12);

  final double laneX;
  final double originY;
  final double beamWidth;

  double _elapsed = 0;
  bool _hasDamagedPlayer = false;

  static const double _warningDuration = 1.15;
  static const double _blastDuration = 0.55;
  static const double _totalDuration = _warningDuration + _blastDuration;

  bool get isFiring => _elapsed >= _warningDuration;

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;

    if (isFiring && !_hasDamagedPlayer && game.phase == GamePhase.playing) {
      final px = game.playerPosition.x;
      final py = game.playerPosition.y;
      if (py >= originY && (px - laneX).abs() <= beamWidth * 0.5 + 14) {
        _hasDamagedPlayer = true;
        game.damagePlayerFromSonicBlast();
      }
    }

    if (_elapsed >= _totalDuration) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    final beamHeight = max(0.0, game.size.y - originY + 20);
    final halfW = beamWidth / 2;

    if (!isFiring) {
      // Phase 1: Clear pulsing blue warning telegraph corridor
      final warnProgress = (_elapsed / _warningDuration).clamp(0.0, 1.0);
      final blink = (_elapsed * (8 + warnProgress * 12)).floor().isEven;

      // Translucent warning corridor fill
      canvas.drawRect(
        Rect.fromLTWH(-halfW, 0, beamWidth, beamHeight),
        Paint()
          ..color = const Color(0xFF00B4FF)
              .withValues(alpha: blink ? 0.22 : 0.08)
          ..isAntiAlias = false,
      );

      // Dashed cyan/blue side boundary rails
      final railPaint = Paint()
        ..color = (blink ? const Color(0xFF00F5D4) : const Color(0xFF0096FF))
        ..isAntiAlias = false;
      for (double y = 0; y < beamHeight; y += 22) {
        canvas.drawRect(Rect.fromLTWH(-halfW, y, 3, 12), railPaint);
        canvas.drawRect(Rect.fromLTWH(halfW - 3, y, 3, 12), railPaint);
      }

      // Downward chevron warning arrows at top of lane
      final chevronPaint = Paint()
        ..color = blink ? Colors.white : const Color(0xFF00F5D4)
        ..isAntiAlias = false;
      for (var i = 0; i < 3; i++) {
        final cy = 22.0 + i * 26.0 + (warnProgress * 14);
        canvas.drawRect(Rect.fromLTWH(-12, cy, 24, 3), chevronPaint);
        canvas.drawRect(Rect.fromLTWH(-7, cy + 3, 14, 3), chevronPaint);
        canvas.drawRect(Rect.fromLTWH(-3, cy + 6, 6, 3), chevronPaint);
      }
      return;
    }

    // Phase 2: Full-power Electric-Blue Sonic Blast Beam!
    final blastT = ((_elapsed - _warningDuration) / _blastDuration).clamp(0.0, 1.0);
    final fade = blastT > 0.7 ? (1.0 - (blastT - 0.7) / 0.3) : 1.0;
    final pulseW = beamWidth * (0.95 + sin(_elapsed * 45) * 0.12) * fade;

    // Outer deep blue aura
    canvas.drawRect(
      Rect.fromLTWH(-pulseW * 0.65, 0, pulseW * 1.3, beamHeight),
      Paint()
        ..color = const Color(0xFF0077FF).withValues(alpha: 0.45 * fade)
        ..isAntiAlias = false,
    );
    // Mid electric sonic blue
    canvas.drawRect(
      Rect.fromLTWH(-pulseW / 2, 0, pulseW, beamHeight),
      Paint()
        ..color = const Color(0xFF00D4FF).withValues(alpha: 0.92 * fade)
        ..isAntiAlias = false,
    );
    // White-hot sonic core
    canvas.drawRect(
      Rect.fromLTWH(-pulseW * 0.22, 0, pulseW * 0.44, beamHeight),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.95 * fade)
        ..isAntiAlias = false,
    );

    // Scrolling horizontal sonic wave rings pulsing down the beam
    final ringPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.8 * fade)
      ..isAntiAlias = false;
    final scroll = (_elapsed * 620) % 48;
    for (double y = scroll; y < beamHeight; y += 48) {
      canvas.drawRect(
        Rect.fromLTWH(-pulseW * 0.72, y, pulseW * 1.44, 4),
        ringPaint,
      );
    }
  }
}
