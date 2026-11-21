import 'package:flutter/material.dart';

import '../main.dart';
import '../widgets/arcade_widgets.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    this.duration = const Duration(milliseconds: 1800),
  });

  final Duration duration;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          _goToGame();
        }
      });
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goToGame() {
    if (_navigated || !mounted) return;
    _navigated = true;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 300),
        pageBuilder: (_, __, ___) => const SpaceArcadeScreen(),
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _goToGame,
      child: Scaffold(
        backgroundColor: const Color(0xFF040612),
        body: Stack(
          fit: StackFit.expand,
          children: [
            SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (context, _) {
                      final progress = _controller.value;
                      const totalSegments = 12;
                      final filled = (progress * totalSegments).ceil();
                      final statusText = progress < 0.45
                          ? 'BOOTING SYSTEMS...'
                          : progress < 0.85
                              ? 'CHARGING CANNONS...'
                              : 'READY PLAYER ONE';

                      return Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Framed pixel-art app logo
                          ArcadePanel(
                            borderColor: ArcadeColors.cyan,
                            padding: const EdgeInsets.all(6),
                            child: Image.asset(
                              'assets/images/app_icon.png',
                              width: 156,
                              height: 156,
                              filterQuality: FilterQuality.none,
                            ),
                          ),
                          const SizedBox(height: 28),
                          Text(
                            'SPACE',
                            style: arcadeTextStyle(
                              fontSize: 30,
                              color: Colors.white,
                              letterSpacing: 4,
                              shadows: const [
                                Shadow(
                                  color: ArcadeColors.magenta,
                                  offset: Offset(4, 4),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'ARCADE',
                            style: arcadeTextStyle(
                              fontSize: 30,
                              color: ArcadeColors.cyan,
                              letterSpacing: 4,
                              shadows: const [
                                Shadow(
                                  color: Color(0xFF1D4ED8),
                                  offset: Offset(4, 4),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 36),
                          // Segmented retro pixel loading bar
                          Container(
                            width: 224,
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: ArcadeColors.panelBg,
                              border: Border.all(
                                color: ArcadeColors.cyan,
                                width: 2,
                              ),
                            ),
                            child: Row(
                              children: List.generate(totalSegments, (i) {
                                final active = i < filled;
                                return Expanded(
                                  child: Container(
                                    height: 12,
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 1.5,
                                    ),
                                    color: active
                                        ? (i >= totalSegments - 2
                                            ? ArcadeColors.gold
                                            : ArcadeColors.cyan)
                                        : Colors.white10,
                                  ),
                                );
                              }),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            statusText,
                            style: arcadeTextStyle(
                              fontSize: 9,
                              color: ArcadeColors.gold,
                              letterSpacing: 1.4,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
            const CrtScanlinesOverlay(),
          ],
        ),
      ),
    );
  }
}
