import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../game/pixel_art.dart';

class ArcadeColors {
  ArcadeColors._();

  static const Color bg = Color(0xFF050714);
  static const Color panelBg = Color(0xFF0B102B);
  static const Color cyan = Color(0xFF00F5D4);
  static const Color magenta = Color(0xFFFF006E);
  static const Color gold = Color(0xFFFFBE0B);
  static const Color green = Color(0xFF39FF14);
  static const Color blue = Color(0xFF3A86FF);
}

TextStyle arcadeTextStyle({
  double fontSize = 12,
  Color color = Colors.white,
  double letterSpacing = 1.0,
  double? height,
  List<Shadow>? shadows,
}) {
  return TextStyle(
    fontFamily: 'PressStart2P',
    fontSize: fontSize,
    color: color,
    letterSpacing: letterSpacing,
    height: height,
    shadows: shadows,
  );
}

/// Chunky tactile 8-bit beveled arcade button that physically presses down.
class ArcadeButton extends StatefulWidget {
  const ArcadeButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color = ArcadeColors.cyan,
    this.textColor = ArcadeColors.bg,
    this.width,
    this.height = 54,
    this.fontSize = 14,
  });

  final String label;
  final VoidCallback onPressed;
  final Color color;
  final Color textColor;
  final double? width;
  final double height;
  final double fontSize;

  @override
  State<ArcadeButton> createState() => _ArcadeButtonState();
}

class _ArcadeButtonState extends State<ArcadeButton> {
  bool _pressed = false;

  Color _darken(Color c, double amount) {
    final hsl = HSLColor.fromColor(c);
    return hsl
        .withLightness((hsl.lightness - amount).clamp(0.0, 1.0))
        .toColor();
  }

  Color _lighten(Color c, double amount) {
    final hsl = HSLColor.fromColor(c);
    return hsl
        .withLightness((hsl.lightness + amount).clamp(0.0, 1.0))
        .toColor();
  }

  @override
  Widget build(BuildContext context) {
    final shadowColor = _darken(widget.color, 0.28);
    final highlightColor = _lighten(widget.color, 0.22);
    const lipDepth = 5.0;

    return GestureDetector(
      onTapDown: (_) {
        setState(() => _pressed = true);
        HapticFeedback.selectionClick();
      },
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onPressed();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: SizedBox(
        width: widget.width,
        height: widget.height + lipDepth,
        child: Stack(
          children: [
            // Bottom 3D lip
            Positioned(
              left: 0,
              right: 0,
              top: lipDepth,
              bottom: 0,
              child: Container(
                decoration: BoxDecoration(
                  color: shadowColor,
                  border: Border.all(color: Colors.black, width: 2),
                ),
              ),
            ),
            // Pressable face
            AnimatedPositioned(
              duration: const Duration(milliseconds: 55),
              left: 0,
              right: 0,
              top: _pressed ? lipDepth : 0,
              bottom: _pressed ? 0 : lipDepth,
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: widget.color,
                  border: Border(
                    top: BorderSide(color: highlightColor, width: 3),
                    left: BorderSide(color: highlightColor, width: 3),
                    right: BorderSide(color: shadowColor, width: 3),
                    bottom: BorderSide(color: shadowColor, width: 3),
                  ),
                ),
                child: Text(
                  widget.label,
                  style: arcadeTextStyle(
                    fontSize: widget.fontSize,
                    color: widget.textColor,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Square pixel-bordered arcade icon button (e.g. Pause).
class ArcadeIconButton extends StatefulWidget {
  const ArcadeIconButton({
    super.key,
    required this.onPressed,
    required this.tooltip,
    required this.child,
    this.borderColor = ArcadeColors.cyan,
  });

  final VoidCallback onPressed;
  final String tooltip;
  final Widget child;
  final Color borderColor;

  @override
  State<ArcadeIconButton> createState() => _ArcadeIconButtonState();
}

class _ArcadeIconButtonState extends State<ArcadeIconButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: widget.tooltip,
      child: GestureDetector(
        onTapDown: (_) {
          setState(() => _pressed = true);
          HapticFeedback.selectionClick();
        },
        onTapUp: (_) {
          setState(() => _pressed = false);
          widget.onPressed();
        },
        onTapCancel: () => setState(() => _pressed = false),
        child: Transform.translate(
          offset: Offset(0, _pressed ? 2 : 0),
          child: Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: ArcadeColors.panelBg.withValues(alpha: 0.9),
              border: Border.all(color: widget.borderColor, width: 2),
              boxShadow: _pressed
                  ? const []
                  : [
                      BoxShadow(
                        color: widget.borderColor.withValues(alpha: 0.35),
                        offset: const Offset(0, 3),
                      ),
                    ],
            ),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

/// Retro cabinet double-bordered pixel frame.
class ArcadePanel extends StatelessWidget {
  const ArcadePanel({
    super.key,
    required this.child,
    this.borderColor = ArcadeColors.cyan,
    this.padding = const EdgeInsets.all(20),
    this.width,
  });

  final Widget child;
  final Color borderColor;
  final EdgeInsetsGeometry padding;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: ArcadeColors.bg,
        border: Border.all(color: borderColor, width: 3),
        boxShadow: [
          BoxShadow(
            color: borderColor.withValues(alpha: 0.28),
            blurRadius: 16,
          ),
        ],
      ),
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          color: ArcadeColors.panelBg.withValues(alpha: 0.94),
          border: Border.all(
            color: borderColor.withValues(alpha: 0.4),
            width: 2,
          ),
        ),
        child: child,
      ),
    );
  }
}

/// Renders a pixel sprite matrix inside a Flutter widget tree.
class PixelSpriteWidget extends StatelessWidget {
  const PixelSpriteWidget({
    super.key,
    required this.rows,
    required this.palette,
    this.pixelSize = 3,
    this.overrideColor,
  });

  final List<String> rows;
  final Map<String, Color> palette;
  final double pixelSize;
  final Color? overrideColor;

  @override
  Widget build(BuildContext context) {
    final width = (rows.isEmpty ? 0 : rows.first.length) * pixelSize;
    final height = rows.length * pixelSize;
    return CustomPaint(
      size: Size(width, height),
      painter: _PixelSpritePainter(
        rows: rows,
        palette: palette,
        pixelSize: pixelSize,
        overrideColor: overrideColor,
      ),
    );
  }
}

class _PixelSpritePainter extends CustomPainter {
  _PixelSpritePainter({
    required this.rows,
    required this.palette,
    required this.pixelSize,
    this.overrideColor,
  });

  final List<String> rows;
  final Map<String, Color> palette;
  final double pixelSize;
  final Color? overrideColor;

  @override
  void paint(Canvas canvas, Size size) {
    drawPixelSprite(
      canvas,
      rows: rows,
      palette: palette,
      pixelSize: pixelSize,
      center: Offset(size.width / 2, size.height / 2),
      overrideColor: overrideColor,
    );
  }

  @override
  bool shouldRepaint(covariant _PixelSpritePainter oldDelegate) {
    return oldDelegate.overrideColor != overrideColor ||
        oldDelegate.pixelSize != pixelSize;
  }
}

/// Classic blinking arcade prompt text (e.g. "INSERT COIN" / "PRESS START").
class BlinkingArcadeText extends StatefulWidget {
  const BlinkingArcadeText({
    super.key,
    required this.text,
    this.style,
    this.interval = const Duration(milliseconds: 650),
  });

  final String text;
  final TextStyle? style;
  final Duration interval;

  @override
  State<BlinkingArcadeText> createState() => _BlinkingArcadeTextState();
}

class _BlinkingArcadeTextState extends State<BlinkingArcadeText>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.interval)
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Opacity(
          opacity: _controller.value > 0.35 ? 1.0 : 0.15,
          child: child,
        );
      },
      child: Text(
        widget.text,
        textAlign: TextAlign.center,
        style: widget.style,
      ),
    );
  }
}

/// Subtle CRT scanlines + cabinet vignette overlay (fully non-interactive).
class CrtScanlinesOverlay extends StatelessWidget {
  const CrtScanlinesOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        size: Size.infinite,
        painter: _CrtScanlinesPainter(),
      ),
    );
  }
}

class _CrtScanlinesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.14)
      ..isAntiAlias = false;

    for (double y = 0; y < size.height; y += 4) {
      canvas.drawRect(Rect.fromLTWH(0, y, size.width, 1.5), linePaint);
    }

    // Subtle CRT edge vignette
    final vignette = Paint()
      ..shader = RadialGradient(
        radius: 0.92,
        colors: [
          Colors.transparent,
          Colors.black.withValues(alpha: 0.36),
        ],
        stops: const [0.68, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), vignette);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
