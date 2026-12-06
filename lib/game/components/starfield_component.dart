import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';

import '../../models/game_state.dart';
import '../space_arcade_game.dart';

class _PixelStar {
  _PixelStar({
    required this.x,
    required this.y,
    required this.speed,
    required this.pixelSize,
    required this.opacity,
    required this.colorIndex,
    required this.isCross,
    required this.twinklePhase,
  });

  double x;
  double y;
  final double speed;
  final double pixelSize;
  final double opacity;
  final int colorIndex;
  final bool isCross;
  double twinklePhase;
}

class StarfieldComponent extends Component
    with HasGameReference<SpaceArcadeGame> {
  StarfieldComponent({int starCount = 96}) : _starCount = starCount;

  final int _starCount;
  final Random _rng = Random();
  final List<_PixelStar> _stars = [];
  double _gridOffset = 0;

  static const Map<SpaceTerrain, List<Color>> _terrainStarColors = {
    SpaceTerrain.deepNebula: [
      Color(0xFFFFFFFF),
      Color(0xFF00F5D4),
      Color(0xFFFFBE0B),
      Color(0xFFC77DFF),
      Color(0xFF38BDF8),
    ],
    SpaceTerrain.crimsonInferno: [
      Color(0xFFFFF1F2),
      Color(0xFFFF2A6D),
      Color(0xFFFF6B00),
      Color(0xFFFFBE0B),
      Color(0xFFFB7185),
    ],
    SpaceTerrain.cyberMatrix: [
      Color(0xFF39FF14),
      Color(0xFF00F5D4),
      Color(0xFF86EFAC),
      Color(0xFFFFFFFF),
      Color(0xFF22D3EE),
    ],
    SpaceTerrain.goldenGalaxy: [
      Color(0xFFFFBE0B),
      Color(0xFFFFF3B0),
      Color(0xFFC77DFF),
      Color(0xFFFFFFFF),
      Color(0xFFF59E0B),
    ],
  };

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
          colorIndex: i % 5,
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

    _gridOffset = (_gridOffset + dt * 52) % 44;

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

    final terrain = game.activeTerrain;

    // Terrain-specific background & atmosphere
    switch (terrain) {
      case SpaceTerrain.deepNebula:
        canvas.drawRect(
          Rect.fromLTWH(0, 0, w, h),
          Paint()..color = const Color(0xFF040612),
        );
        canvas.drawRect(
          Rect.fromLTWH(0, h * 0.18, w, h * 0.22),
          Paint()..color = const Color(0xFF0A0F28),
        );
        canvas.drawRect(
          Rect.fromLTWH(0, h * 0.62, w, h * 0.18),
          Paint()..color = const Color(0xFF080C22),
        );

      case SpaceTerrain.crimsonInferno:
        canvas.drawRect(
          Rect.fromLTWH(0, 0, w, h),
          Paint()..color = const Color(0xFF14040A),
        );
        canvas.drawRect(
          Rect.fromLTWH(0, h * 0.12, w, h * 0.28),
          Paint()..color = const Color(0xFF230812),
        );
        canvas.drawRect(
          Rect.fromLTWH(0, h * 0.58, w, h * 0.26),
          Paint()..color = const Color(0xFF1E090D),
        );
        // Scrolling lava-ember horizontal scan bands
        final emberPaint = Paint()
          ..color = const Color(0x22FF4D6D)
          ..isAntiAlias = false;
        for (double y = _gridOffset; y < h; y += 88) {
          canvas.drawRect(Rect.fromLTWH(0, y, w, 3), emberPaint);
        }

      case SpaceTerrain.cyberMatrix:
        canvas.drawRect(
          Rect.fromLTWH(0, 0, w, h),
          Paint()..color = const Color(0xFF021114),
        );
        // Retro synthwave scrolling pixel grid
        final gridPaint = Paint()
          ..color = const Color(0x1E39FF14)
          ..isAntiAlias = false;
        for (double x = 0; x < w; x += 44) {
          canvas.drawRect(Rect.fromLTWH(x, 0, 1.5, h), gridPaint);
        }
        for (double y = _gridOffset; y < h; y += 44) {
          canvas.drawRect(Rect.fromLTWH(0, y, w, 1.5), gridPaint);
        }

      case SpaceTerrain.goldenGalaxy:
        canvas.drawRect(
          Rect.fromLTWH(0, 0, w, h),
          Paint()..color = const Color(0xFF0D0620),
        );
        canvas.drawRect(
          Rect.fromLTWH(0, h * 0.2, w, h * 0.24),
          Paint()..color = const Color(0xFF1A0D38),
        );
        canvas.drawRect(
          Rect.fromLTWH(0, h * 0.64, w, h * 0.2),
          Paint()..color = const Color(0xFF21132E),
        );
    }

    // Crisp square pixel stars & cross stars
    final palette = _terrainStarColors[terrain]!;
    final starPaint = Paint()..isAntiAlias = false;
    for (final star in _stars) {
      final twinkle = 0.65 + 0.35 * sin(star.twinklePhase);
      final baseColor = palette[star.colorIndex % palette.length];
      starPaint.color = baseColor.withValues(alpha: star.opacity * twinkle);
      final sx = (star.x / 2).floorToDouble() * 2;
      final sy = (star.y / 2).floorToDouble() * 2;
      final s = star.pixelSize;

      if (star.isCross) {
        canvas.drawRect(Rect.fromLTWH(sx, sy - s, s, s * 3), starPaint);
        canvas.drawRect(Rect.fromLTWH(sx - s, sy, s * 3, s), starPaint);
      } else {
        canvas.drawRect(Rect.fromLTWH(sx, sy, s, s), starPaint);
      }
    }
  }
}
