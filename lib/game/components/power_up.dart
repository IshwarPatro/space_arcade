import 'dart:math';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../../models/game_state.dart';
import '../space_arcade_game.dart';

class PowerUpPickup extends PositionComponent
    with HasGameReference<SpaceArcadeGame>, CollisionCallbacks {
  PowerUpPickup({
    required Vector2 position,
    required this.type,
  }) : super(
          position: position,
          size: Vector2.all(30),
          anchor: Anchor.center,
        );

  final PowerUpType type;
  double _time = 0;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    add(CircleHitbox());
  }

  @override
  void update(double dt) {
    super.update(dt);
    _time += dt;
    position.y += 115 * dt;
    position.x += sin(_time * 4) * 18 * dt;

    if (position.y > game.size.y + 40) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    final center = Offset(size.x / 2, size.y / 2);
    final pulse = 1.0 + sin(_time * 7) * 0.08;
    final radius = (size.x / 2) * pulse;
    final color = type.color;

    // Outer glow
    canvas.drawCircle(
      center,
      radius + 4,
      Paint()
        ..color = color.withValues(alpha: 0.32)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );

    // Orb body
    canvas.drawCircle(
      center,
      radius,
      Paint()..color = const Color(0xFF0D1433),
    );
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4,
    );

    // Letter emblem
    final glyph = switch (type) {
      PowerUpType.rapidFire => 'R',
      PowerUpType.tripleShot => '3X',
      PowerUpType.shield => 'S',
      PowerUpType.repair => '+',
    };

    final painter = TextPainter(
      text: TextSpan(
        text: glyph,
        style: TextStyle(
          color: color,
          fontSize: glyph.length > 1 ? 11 : 14,
          fontWeight: FontWeight.w900,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    painter.paint(
      canvas,
      Offset(center.dx - painter.width / 2, center.dy - painter.height / 2),
    );
  }
}
