import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';

import '../space_arcade_game.dart';

class _PixelStar {
  _PixelStar({
    required this.x,
    required this.y,
    required this.speed,
    required this.pixelSize,
    required this.opacity,
    required this.color,
    required this.isCross,
    required this.twinklePhase,
  });

  double x;
  double y;
  final double speed;
  final double pixelSize;
  final double opacity;
  final Color color;
  final bool isCross;
  double twinklePhase;
}

class StarfieldComponent extends Component
    with HasGameReference<SpaceArcadeGame> {
  StarfieldComponent({int starCount = 96}) : _starCount = starCount;

  final int _starCount;
  final Random _rng = Random();
  final List<_PixelStar> _stars = [];

  static const _starColors = [
    Color(0xFFFFFFFF),
    Color(0xFF00F5D4),
    Color(0xFFFFBE0B),
    Color(0xFFC77DFF),
    Color(0xFF38BDF8),
  ];

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _populateStars();
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    if (_stars.isEmpty && size.x > 0 && size.y > 0) {
      _populateStars();
    }
  }

  void _populateStars() {
    _stars.clear();
    final w = game.size.x > 0 ? game.size.x : 400.0;
    final h = game.size.y > 0 ? game.size.y : 800.0;

    for (var i = 0; i < _starCount; i++) {
      final layer = i % 3;
      final speed = switch (layer) {
        0 => 26.0 + _rng.nextDouble() * 16.0,
        1 => 60.0 + _rng.nextDouble() * 28.0,
        _ => 118.0 + _rng.nextDouble() * 52.0,
      };
      final pixelSize = switch (layer) {
        0 => 2.0,
        1 => 3.0,
        _ => 4.0,
      };
      final opacity = switch (layer) {
        0 => 0.4,
        1 => 0.65,
        _ => 0.92,
      };

      _stars.add(
        _PixelStar(
          x: _rng.nextDouble() * w,
          y: _rng.nextDouble() * h,
          speed: speed,
          pixelSize: pixelSize,
          opacity: opacity,
          color: _starColors[_rng.nextInt(_starColors.length)],
          isCross: layer == 2 && i % 9 == 0,
          twinklePhase: _rng.nextDouble() * pi * 2,
        ),
      );
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    final w = game.size.x;
    final h = game.size.y;
    if (w <= 0 || h <= 0) return;

    for (final star in _stars) {
      star.y += star.speed * dt;
      star.twinklePhase += dt * 4.5;
      if (star.y > h + 8) {
        star.y = -8;
        star.x = _rng.nextDouble() * w;
      }
    }
  }

  @override
  void render(Canvas canvas) {
    final w = game.size.x;
    final h = game.size.y;
    if (w <= 0 || h <= 0) return;

    // Deep retro cabinet space background
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..color = const Color(0xFF040612),
    );

    // Subtle pixel grid horizon bands for arcade depth
    final bandPaint = Paint()..color = const Color(0xFF0A0F28);
    canvas.drawRect(Rect.fromLTWH(0, h * 0.18, w, h * 0.22), bandPaint);
    canvas.drawRect(
      Rect.fromLTWH(0, h * 0.62, w, h * 0.18),
      Paint()..color = const Color(0xFF080C22),
    );

    final starPaint = Paint()..isAntiAlias = false;
    for (final star in _stars) {
      final twinkle = 0.65 + 0.35 * sin(star.twinklePhase);
      starPaint.color = star.color.withValues(alpha: star.opacity * twinkle);
      final sx = (star.x / 2).floorToDouble() * 2;
      final sy = (star.y / 2).floorToDouble() * 2;
      final s = star.pixelSize;

      if (star.isCross) {
        // 5-pixel retro cross star
        canvas.drawRect(Rect.fromLTWH(sx, sy - s, s, s * 3), starPaint);
        canvas.drawRect(Rect.fromLTWH(sx - s, sy, s * 3, s), starPaint);
      } else {
        canvas.drawRect(Rect.fromLTWH(sx, sy, s, s), starPaint);
      }
    }
  }
}
