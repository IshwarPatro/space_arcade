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
      if (other.type == EnemyType.boss || other.type == EnemyType.cthulhu) {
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
