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
          size: Vector2(6, 16),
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
    final outer = Paint()
      ..color = color
      ..isAntiAlias = false;
    final core = Paint()
      ..color = Colors.white
      ..isAntiAlias = false;

    // Crisp stepped pixel laser bolt
    canvas.drawRect(Rect.fromLTWH(0, 2, size.x, size.y - 4), outer);
    canvas.drawRect(Rect.fromLTWH(1.5, 0, size.x - 3, size.y), outer);
    canvas.drawRect(Rect.fromLTWH(2, 3, size.x - 4, size.y - 6), core);
  }
}

class EnemyBullet extends PositionComponent
    with HasGameReference<SpaceArcadeGame>, CollisionCallbacks {
  EnemyBullet({
    required Vector2 position,
    required this.velocity,
    this.color = const Color(0xFFFF2A6D),
  }) : super(
          position: position,
          size: Vector2.all(10),
          anchor: Anchor.center,
        );

  final Vector2 velocity;
  final Color color;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    add(RectangleHitbox());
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
    final outer = Paint()
      ..color = color
      ..isAntiAlias = false;
    final core = Paint()
      ..color = Colors.white
      ..isAntiAlias = false;

    // Pixelated diamond plasma pellet
    canvas.drawRect(Rect.fromLTWH(2, 0, size.x - 4, size.y), outer);
    canvas.drawRect(Rect.fromLTWH(0, 2, size.x, size.y - 4), outer);
    canvas.drawRect(Rect.fromLTWH(3, 3, size.x - 6, size.y - 6), core);
  }
}
