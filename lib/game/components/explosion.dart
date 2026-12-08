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

/// Dramatic nuclear detonation shockwave + screen flash + fiery pixel rings.
class NukeAnimationEffect extends PositionComponent {
  NukeAnimationEffect({
    required Vector2 position,
    required this.viewportSize,
  }) : super(position: position, anchor: Anchor.center, priority: 20);

  final Vector2 viewportSize;
  double _elapsed = 0;
  static const double _duration = 0.95;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    final rng = Random();
    add(
      ParticleSystemComponent(
        particle: Particle.generate(
          count: 58,
          lifespan: 0.85,
          generator: (i) {
            final angle = rng.nextDouble() * pi * 2;
            final speed = 90 + rng.nextDouble() * 340;
            final vx = cos(angle) * speed;
            final vy = sin(angle) * speed;
            final pSize = i % 3 == 0 ? 9.0 : 6.0;
            final pColor = switch (i % 4) {
              0 => const Color(0xFFFF4D00),
              1 => const Color(0xFFFFBE0B),
              2 => const Color(0xFFFF006E),
              _ => Colors.white,
            };
            return AcceleratedParticle(
              speed: Vector2(vx, vy),
              acceleration: Vector2(-vx * 1.4, -vy * 1.4),
              child: ComputedParticle(
                renderer: (canvas, particle) {
                  final alpha = (1.0 - particle.progress).clamp(0.0, 1.0);
                  final s = pSize * (1.0 - particle.progress * 0.4);
                  canvas.drawRect(
                    Rect.fromLTWH(-s / 2, -s / 2, s, s),
                    Paint()
                      ..color = pColor.withValues(alpha: alpha)
                      ..isAntiAlias = false,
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
    if (_elapsed >= _duration) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    final t = (_elapsed / _duration).clamp(0.0, 1.0);

    // Brief white/amber nuclear flash across viewport
    if (t < 0.25) {
      final flashAlpha = (1.0 - t / 0.25) * 0.65;
      canvas.drawRect(
        Rect.fromLTWH(
          -position.x,
          -position.y,
          viewportSize.x,
          viewportSize.y,
        ),
        Paint()..color = const Color(0xFFFFF3B0).withValues(alpha: flashAlpha),
      );
    }

    // Expanding stepped pixel blast rings
    for (var ring = 0; ring < 3; ring++) {
      final rt = (t - ring * 0.09).clamp(0.0, 1.0);
      if (rt <= 0) continue;
      final r = 24 + rt * 260;
      final alpha = (1.0 - rt) * 0.9;
      final ringColor = switch (ring) {
        0 => Colors.white,
        1 => const Color(0xFFFFBE0B),
        _ => const Color(0xFFFF4D00),
      };
      canvas.drawRect(
        Rect.fromCenter(center: Offset.zero, width: r * 2, height: r * 2),
        Paint()
          ..color = ringColor.withValues(alpha: alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6.0 - ring * 1.5
          ..isAntiAlias = false,
      );
    }

    // Glowing nuclear core fireball
    if (t < 0.55) {
      final coreSize = 86 * (1.0 - t / 0.55);
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset.zero,
          width: coreSize,
          height: coreSize,
        ),
        Paint()
          ..color = const Color(0xFFFF4D00).withValues(alpha: 0.85)
          ..isAntiAlias = false,
      );
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset.zero,
          width: coreSize * 0.5,
          height: coreSize * 0.5,
        ),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.95)
          ..isAntiAlias = false,
      );
    }
  }
}

/// Full-screen crimson-red Heavy Laser sweep that wipes the entire wave.
class HeavyLaserSweepEffect extends PositionComponent {
  HeavyLaserSweepEffect({required this.viewportSize})
      : super(position: Vector2.zero(), priority: 25);

  final Vector2 viewportSize;
  double _elapsed = 0;
  static const double _duration = 0.85;

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;
    if (_elapsed >= _duration) {
      removeFromParent();
    }
  }

  @override
  void render(Canvas canvas) {
    final t = (_elapsed / _duration).clamp(0.0, 1.0);
    final intensity = t < 0.2
        ? (t / 0.2)
        : (1.0 - ((t - 0.2) / 0.8)).clamp(0.0, 1.0);

    // Full-screen crimson laser flood
    canvas.drawRect(
      Rect.fromLTWH(0, 0, viewportSize.x, viewportSize.y),
      Paint()
        ..color = const Color(0xFFFF1744).withValues(alpha: intensity * 0.72)
        ..isAntiAlias = false,
    );

    // Intense vertical pixel laser columns across the screen
    final colPaint = Paint()
      ..color = const Color(0xFFFF5252).withValues(alpha: intensity * 0.9)
      ..isAntiAlias = false;
    final corePaint = Paint()
      ..color = Colors.white.withValues(alpha: intensity * 0.85)
      ..isAntiAlias = false;

    const columns = 6;
    final step = viewportSize.x / columns;
    for (var i = 0; i < columns; i++) {
      final cx = step * (i + 0.5);
      final w = step * 0.55 * intensity;
      canvas.drawRect(
        Rect.fromLTWH(cx - w / 2, 0, w, viewportSize.y),
        colPaint,
      );
      canvas.drawRect(
        Rect.fromLTWH(cx - w * 0.22, 0, w * 0.44, viewportSize.y),
        corePaint,
      );
    }
  }
}
