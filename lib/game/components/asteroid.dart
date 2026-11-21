import 'dart:math';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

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
  late final List<Offset> _vertices;
  double _hitFlash = 0;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    final rng = Random();
    _rotationSpeed = (rng.nextDouble() - 0.5) * 2.6;

    const sides = 9;
    _vertices = List.generate(sides, (i) {
      final a = (i / sides) * pi * 2;
      final r = radius * (0.76 + rng.nextDouble() * 0.28);
      return Offset(cos(a) * r, sin(a) * r);
    });

    add(CircleHitbox(radius: radius * 0.86, position: Vector2.all(radius * 0.14)));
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
    canvas.save();
    canvas.translate(size.x / 2, size.y / 2);

    final path = Path()..addPolygon(_vertices, true);
    final fillColor = _hitFlash > 0
        ? const Color(0xFFF8FAFC)
        : const Color(0xFF475569);
    canvas.drawPath(path, Paint()..color = fillColor);
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFF94A3B8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    // Subtle surface craters
    if (_hitFlash <= 0) {
      final craterPaint = Paint()..color = const Color(0xFF334155);
      canvas.drawCircle(
        Offset(-radius * 0.25, -radius * 0.15),
        radius * 0.18,
        craterPaint,
      );
      canvas.drawCircle(
        Offset(radius * 0.22, radius * 0.2),
        radius * 0.13,
        craterPaint,
      );
    }

    canvas.restore();
  }
}
