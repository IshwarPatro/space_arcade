import 'dart:math';

import 'package:flame/components.dart';
import 'package:flame/particles.dart';
import 'package:flutter/material.dart';

class ExplosionEffect extends PositionComponent {
  ExplosionEffect({
    required Vector2 position,
    required this.color,
    this.radius = 28,
    this.particleCount = 18,
  }) : super(position: position, anchor: Anchor.center);

  final Color color;
  final double radius;
  final int particleCount;

  double _elapsed = 0;
  static const double _ringDuration = 0.28;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    final rng = Random();

    add(
      ParticleSystemComponent(
        particle: Particle.generate(
          count: particleCount,
          lifespan: 0.45,
          generator: (i) {
            final angle = rng.nextDouble() * pi * 2;
            final speed = 55 + rng.nextDouble() * (radius * 5.0);
            final vx = cos(angle) * speed;
            final vy = sin(angle) * speed;
            final pSize = i % 3 == 0 ? 6.0 : 4.0;
            final pColor = switch (i % 3) {
              0 => color,
              1 => const Color(0xFFFFBE0B),
              _ => Colors.white,
            };
            return AcceleratedParticle(
              speed: Vector2(vx, vy),
              acceleration: Vector2(-vx * 1.8, -vy * 1.8),
              child: ComputedParticle(
                renderer: (canvas, particle) {
                  final alpha = (1.0 - particle.progress).clamp(0.0, 1.0);
                  final paint = Paint()
                    ..color = pColor.withValues(alpha: alpha)
                    ..isAntiAlias = false;
                  final s = pSize * (1.0 - particle.progress * 0.45);
                  canvas.drawRect(Rect.fromLTWH(-s / 2, -s / 2, s, s), paint);
                },
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;
    if (_elapsed >= 0.52) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    if (_elapsed < _ringDuration) {
      final t = (_elapsed / _ringDuration).clamp(0.0, 1.0);
      final half = radius * (0.4 + t * 1.15);
      final alpha = (1.0 - t) * 0.85;
      final paint = Paint()
        ..color = color.withValues(alpha: alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0
        ..isAntiAlias = false;
      canvas.drawRect(
        Rect.fromCenter(center: Offset.zero, width: half * 2, height: half * 2),
        paint,
      );
    }
  }
}

class FloatingScoreText extends PositionComponent {
  FloatingScoreText({
    required Vector2 position,
    required this.text,
    this.color = const Color(0xFF00F5D4),
  }) : super(position: position, anchor: Anchor.center);

  final String text;
  final Color color;
  double _elapsed = 0;
  static const double _duration = 0.75;

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;
    position.y -= 42 * dt;
    if (_elapsed >= _duration) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    final alpha = (1.0 - _elapsed / _duration).clamp(0.0, 1.0);
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: 'PressStart2P',
          color: color.withValues(alpha: alpha),
          fontSize: 10,
          shadows: [
            Shadow(
              color: Colors.black.withValues(alpha: alpha),
              offset: const Offset(2, 2),
            ),
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, Offset(-painter.width / 2, -painter.height / 2));
  }
}
