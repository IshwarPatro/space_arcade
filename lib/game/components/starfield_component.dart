import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';

import '../space_arcade_game.dart';

class _Star {
  _Star({
    required this.x,
    required this.y,
    required this.speed,
    required this.radius,
    required this.opacity,
    required this.color,
  });

  double x;
  double y;
  final double speed;
  final double radius;
  final double opacity;
  final Color color;
}

class StarfieldComponent extends Component with HasGameReference<SpaceArcadeGame> {
  StarfieldComponent({int starCount = 95}) : _starCount = starCount;

  final int _starCount;
  final Random _rng = Random();
  final List<_Star> _stars = [];
  double _nebulaShift = 0;

  static const _starColors = [
    Color(0xFFFFFFFF),
    Color(0xFFB8E1FF),
    Color(0xFFFFE5B4),
    Color(0xFFD0BFFF),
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
      // 3 depth layers
      final layer = i % 3;
      final speed = switch (layer) {
        0 => 28.0 + _rng.nextDouble() * 18.0,
        1 => 62.0 + _rng.nextDouble() * 30.0,
        _ => 120.0 + _rng.nextDouble() * 55.0,
      };
      final radius = switch (layer) {
        0 => 0.9 + _rng.nextDouble() * 0.5,
        1 => 1.3 + _rng.nextDouble() * 0.7,
        _ => 1.8 + _rng.nextDouble() * 1.0,
      };
      final opacity = switch (layer) {
        0 => 0.35 + _rng.nextDouble() * 0.25,
        1 => 0.55 + _rng.nextDouble() * 0.25,
        _ => 0.75 + _rng.nextDouble() * 0.25,
      };

      _stars.add(
        _Star(
          x: _rng.nextDouble() * w,
          y: _rng.nextDouble() * h,
          speed: speed,
          radius: radius,
          opacity: opacity,
          color: _starColors[_rng.nextInt(_starColors.length)],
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

    _nebulaShift = (_nebulaShift + dt * 12) % (h * 2);

    for (final star in _stars) {
      star.y += star.speed * dt;
      if (star.y > h + 4) {
        star.y = -4;
        star.x = _rng.nextDouble() * w;
      }
    }
  }

  @override
  void render(Canvas canvas) {
    final w = game.size.x;
    final h = game.size.y;
    if (w <= 0 || h <= 0) return;

    // Deep space background gradient
    final bgPaint = Paint()
      ..shader = Gradient.linear(
        Offset.zero,
        Offset(0, h),
        const [
          Color(0xFF050714),
          Color(0xFF0A0F2C),
          Color(0xFF070B1E),
        ],
        const [0.0, 0.55, 1.0],
      );
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), bgPaint);

    // Subtle drifting nebula glows
    final nebula1Center = Offset(w * 0.22, (h * 0.28 + _nebulaShift * 0.35) % (h + 240) - 120);
    final nebula1 = Paint()
      ..shader = Gradient.radial(
        nebula1Center,
        w * 0.55,
        const [Color(0x226C2BD9), Color(0x006C2BD9)],
      );
    canvas.drawCircle(nebula1Center, w * 0.55, nebula1);

    final nebula2Center = Offset(w * 0.8, (h * 0.65 + _nebulaShift * 0.22) % (h + 260) - 130);
    final nebula2 = Paint()
      ..shader = Gradient.radial(
        nebula2Center,
        w * 0.48,
        const [Color(0x1C00B4D8), Color(0x0000B4D8)],
      );
    canvas.drawCircle(nebula2Center, w * 0.48, nebula2);

    // Stars
    final starPaint = Paint();
    for (final star in _stars) {
      starPaint.color = star.color.withValues(alpha: star.opacity);
      canvas.drawCircle(Offset(star.x, star.y), star.radius, starPaint);
    }
  }
}
