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
  static const double _ringDuration = 0.32;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    final rng = Random();

    add(
      ParticleSystemComponent(
        particle: Particle.generate(
          count: particleCount,
          lifespan: 0.48,
          generator: (i) {
            final angle = rng.nextDouble() * pi * 2;
            final speed = 55 + rng.nextDouble() * (radius * 5.2);
            final vx = cos(angle) * speed;
            final vy = sin(angle) * speed;
            final pSize = 1.8 + rng.nextDouble() * 3.0;
            final pColor = i.isEven ? color : Colors.white;
            return AcceleratedParticle(
              speed: Vector2(vx, vy),
              acceleration: Vector2(-vx * 1.8, -vy * 1.8),
              child: ComputedParticle(
                renderer: (canvas, particle) {
                  final alpha = (1.0 - particle.progress).clamp(0.0, 1.0);
                  final paint = Paint()
                    ..color = pColor.withValues(alpha: alpha);
                  canvas.drawCircle(
                    Offset.zero,
                    pSize * (1.0 - particle.progress * 0.55),
                    paint,
                  );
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
    if (_elapsed >= 0.55) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    if (_elapsed < _ringDuration) {
      final t = (_elapsed / _ringDuration).clamp(0.0, 1.0);
      final ringRadius = radius * (0.35 + t * 1.35);
      final alpha = (1.0 - t) * 0.75;
      final paint = Paint()
        ..color = color.withValues(alpha: alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0 * (1.0 - t * 0.7);
      canvas.drawCircle(Offset.zero, ringRadius, paint);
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
          color: color.withValues(alpha: alpha),
          fontSize: 14,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.8,
          shadows: [
            Shadow(
              color: Colors.black.withValues(alpha: alpha * 0.8),
              blurRadius: 4,
            ),
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, Offset(-painter.width / 2, -painter.height / 2));
  }
}
