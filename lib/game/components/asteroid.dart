import 'dart:math';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../pixel_art.dart';
import '../space_arcade_game.dart';
import 'bullet.dart';

class Asteroid extends PositionComponent
    with HasGameReference<SpaceArcadeGame>, CollisionCallbacks {
  Asteroid({
    required Vector2 position,
    required this.radius,
    required this.velocity,
    required this.hp,
    required this.scoreValue,
  }) : super(
          position: position,
          size: Vector2.all(radius * 2),
          anchor: Anchor.center,
        );

  final double radius;
  final Vector2 velocity;
  int hp;
  final int scoreValue;

  late final double _rotationSpeed;
  late final List<String> _sprite;
  double _hitFlash = 0;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    final rng = Random();
    _rotationSpeed = (rng.nextDouble() - 0.5) * 2.2;
    _sprite = rng.nextBool() ? PixelSprites.asteroidA : PixelSprites.asteroidB;

    add(
      CircleHitbox(
        radius: radius * 0.85,
        position: Vector2.all(radius * 0.15),
      ),
    );
  }

  @override
  void update(double dt) {
    super.update(dt);
    position += velocity * dt;
    angle += _rotationSpeed * dt;

    if (_hitFlash > 0) {
      _hitFlash = max(0, _hitFlash - dt);
    }

    if (position.y > game.size.y + radius + 40 ||
        position.x < -radius - 40 ||
        position.x > game.size.x + radius + 40) {
      removeFromParent();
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
      _hitFlash = 0.08;
      if (hp <= 0) {
        game.onAsteroidDestroyed(position.clone(), scoreValue, radius);
        removeFromParent();
      }
    }
  }

  void destroyFromCollision() {
    game.spawnExplosion(
      position.clone(),
      color: const Color(0xFF94A3B8),
      radius: radius,
    );
    removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    drawPixelSprite(
      canvas,
      rows: _sprite,
      palette: const {
        'G': Color(0xFF64748B),
        'D': Color(0xFF334155),
      },
      pixelSize: (radius * 2) / 10,
      center: Offset(size.x / 2, size.y / 2),
      overrideColor: _hitFlash > 0 ? Colors.white : null,
    );
  }
}
