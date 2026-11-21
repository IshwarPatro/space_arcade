import 'package:flutter/material.dart';

import '../game/space_arcade_game.dart';
import '../models/game_state.dart';
import '../widgets/arcade_widgets.dart';

class GameOverOverlay extends StatelessWidget {
  const GameOverOverlay({super.key, required this.game});

  static const String id = 'game_over';

  final SpaceArcadeGame game;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xCC040612),
      child: Center(
        child: ValueListenableBuilder<HudSnapshot>(
          valueListenable: game.hudNotifier,
          builder: (context, hud, _) {
            return ArcadePanel(
              width: 318,
              borderColor: ArcadeColors.magenta,
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'GAME OVER',
                    style: arcadeTextStyle(
                      fontSize: 22,
                      color: ArcadeColors.magenta,
                      letterSpacing: 2,
                      shadows: const [
                        Shadow(color: Colors.black, offset: Offset(3, 3)),
                      ],
                    ),
                  ),
                  if (hud.isNewHighScore) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: ArcadeColors.gold.withValues(alpha: 0.16),
                        border: Border.all(color: ArcadeColors.gold, width: 2),
                      ),
                      child: BlinkingArcadeText(
                        text: 'NEW HI-SCORE!',
                        style: arcadeTextStyle(
                          fontSize: 9,
                          color: ArcadeColors.gold,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 22),
                  _ArcadeResultRow(
                    label: 'SCORE',
                    value: '${hud.score}',
                    valueColor: ArcadeColors.cyan,
                  ),
                  const SizedBox(height: 12),
                  _ArcadeResultRow(
                    label: 'HI-SCORE',
                    value: '${hud.highScore}',
                    valueColor: ArcadeColors.gold,
                  ),
                  const SizedBox(height: 12),
                  _ArcadeResultRow(
                    label: 'WAVE',
                    value: '${hud.wave}',
                    valueColor: Colors.white,
                  ),
                  const SizedBox(height: 12),
                  _ArcadeResultRow(
                    label: 'KILLS',
                    value: '${hud.enemiesDefeated}',
                    valueColor: Colors.white,
                  ),
                  const SizedBox(height: 26),
                  ArcadeButton(
                    label: 'PLAY AGAIN',
                    onPressed: game.startGame,
                    color: ArcadeColors.cyan,
                    textColor: ArcadeColors.bg,
                    width: double.infinity,
                    height: 50,
                    fontSize: 13,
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
            );
          },
        ),
      ),
    );
  }
}

class _ArcadeResultRow extends StatelessWidget {
  const _ArcadeResultRow({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: arcadeTextStyle(
            fontSize: 10,
            color: Colors.white60,
          ),
        ),
        Text(
          value,
          style: arcadeTextStyle(
            fontSize: 13,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}
