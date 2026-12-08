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
    add(RectangleHitbox());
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
    final color = type.color;
    final blink = (_time * 8).floor().isEven;

    // Pixel crate body
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.x, size.y),
      Paint()
        ..color = const Color(0xFF0A0F28)
        ..isAntiAlias = false,
    );

    // Blinking pixel outer border
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.x, size.y),
      Paint()
        ..color = blink ? color : Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..isAntiAlias = false,
    );

    // Inner corner pixels
    final cornerPaint = Paint()
      ..color = color
      ..isAntiAlias = false;
    canvas.drawRect(const Rect.fromLTWH(3, 3, 3, 3), cornerPaint);
    canvas.drawRect(Rect.fromLTWH(size.x - 6, 3, 3, 3), cornerPaint);
    canvas.drawRect(Rect.fromLTWH(3, size.y - 6, 3, 3), cornerPaint);
    canvas.drawRect(
      Rect.fromLTWH(size.x - 6, size.y - 6, 3, 3),
      cornerPaint,
    );

    final glyph = switch (type) {
      PowerUpType.rapidFire => 'R',
      PowerUpType.tripleShot => '3X',
      PowerUpType.shield => 'S',
      PowerUpType.goldenShield => 'GS',
      PowerUpType.nuke => 'NK',
      PowerUpType.heavyLaser => 'HL',
      PowerUpType.redRotate => 'RR',
      PowerUpType.goldenRotate => 'GR',
      PowerUpType.repair => '+',
    };

    final painter = TextPainter(
      text: TextSpan(
        text: glyph,
        style: TextStyle(
          fontFamily: 'PressStart2P',
          color: color,
          fontSize: glyph.length > 1 ? 8 : 11,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    painter.paint(
      canvas,
      Offset(
        (size.x - painter.width) / 2,
        (size.y - painter.height) / 2 + 1,
      ),
    );
  }
}
