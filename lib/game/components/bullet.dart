import 'dart:math';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../space_arcade_game.dart';

class PlayerBullet extends PositionComponent
    with HasGameReference<SpaceArcadeGame>, CollisionCallbacks {
  PlayerBullet({
    required Vector2 position,
    Vector2? velocity,
    this.damage = 1,
    this.color = const Color(0xFF00F5D4),
  })  : velocity = velocity ?? Vector2(0, -640),
        super(
          position: position,
          size: Vector2(6, 18),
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
        position.x < -30 ||
        position.x > game.size.x + 30) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    final rect = Rect.fromLTWH(0, 0, size.x, size.y);
    final glowPaint = Paint()
      ..color = color.withValues(alpha: 0.45)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect.inflate(2), const Radius.circular(4)),
      glowPaint,
    );

    final corePaint = Paint()..color = color;
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(3)),
      corePaint,
    );

    final innerPaint = Paint()..color = Colors.white.withValues(alpha: 0.9);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.x * 0.28, 2, size.x * 0.44, size.y - 4),
        const Radius.circular(2),
      ),
      innerPaint,
    );
  }
}

class EnemyBullet extends PositionComponent
    with HasGameReference<SpaceArcadeGame>, CollisionCallbacks {
  EnemyBullet({
    required Vector2 position,
    required this.velocity,
    this.color = const Color(0xFFFF4D6D),
  }) : super(
          position: position,
          size: Vector2.all(11),
          anchor: Anchor.center,
        );

  final Vector2 velocity;
  final Color color;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    add(CircleHitbox());
  }

  @override
  void update(double dt) {
    super.update(dt);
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
    final center = Offset(size.x / 2, size.y / 2);
    final radius = size.x / 2;

    canvas.drawCircle(
      center,
      radius + 3,
      Paint()
        ..color = color.withValues(alpha: 0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
    canvas.drawCircle(center, radius, Paint()..color = color);
    canvas.drawCircle(center, radius * 0.45, Paint()..color = Colors.white);
  }
}
