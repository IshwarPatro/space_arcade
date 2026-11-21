import 'package:flutter/material.dart';

import '../game/space_arcade_game.dart';
import '../widgets/arcade_widgets.dart';

class PauseOverlay extends StatelessWidget {
  const PauseOverlay({super.key, required this.game});

  static const String id = 'pause';

  final SpaceArcadeGame game;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xBB040612),
      child: Center(
        child: ArcadePanel(
          width: 300,
          borderColor: ArcadeColors.cyan,
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'PAUSED',
                style: arcadeTextStyle(
                  fontSize: 22,
                  color: ArcadeColors.gold,
                  letterSpacing: 3,
                  shadows: const [
                    Shadow(color: ArcadeColors.magenta, offset: Offset(3, 3)),
                  ],
                ),
              ),
              const SizedBox(height: 26),
              ArcadeButton(
                label: 'RESUME',
                onPressed: game.resumeGame,
                color: ArcadeColors.cyan,
                textColor: ArcadeColors.bg,
                width: double.infinity,
                height: 48,
                fontSize: 13,
              ),
              const SizedBox(height: 14),
              ArcadeButton(
                label: 'RESTART',
                onPressed: game.startGame,
                color: ArcadeColors.gold,
                textColor: ArcadeColors.bg,
                width: double.infinity,
                height: 46,
                fontSize: 12,
              ),
              const SizedBox(height: 14),
              ArcadeButton(
                label: 'MAIN MENU',
                onPressed: game.returnToMenu,
                color: const Color(0xFF334155),
                textColor: Colors.white,
                width: double.infinity,
                height: 44,
                fontSize: 11,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
