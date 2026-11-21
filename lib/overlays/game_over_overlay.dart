import 'package:flutter/material.dart';

import '../game/space_arcade_game.dart';
import '../models/game_state.dart';

class GameOverOverlay extends StatelessWidget {
  const GameOverOverlay({super.key, required this.game});

  static const String id = 'game_over';

  final SpaceArcadeGame game;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xBB050714),
      child: Center(
        child: ValueListenableBuilder<HudSnapshot>(
          valueListenable: game.hudNotifier,
          builder: (context, hud, _) {
            return Container(
              width: 300,
              padding: const EdgeInsets.all(26),
              decoration: BoxDecoration(
                color: const Color(0xFF0D1433),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: const Color(0xFFFF4D6D).withValues(alpha: 0.6),
                  width: 1.5,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'GAME OVER',
                    style: TextStyle(
                      color: Color(0xFFFF4D6D),
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 3.5,
                    ),
                  ),
                  if (hud.isNewHighScore) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0x33FFBE0B),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFFFBE0B)),
                      ),
                      child: const Text(
                        'NEW HIGH SCORE!',
                        style: TextStyle(
                          color: Color(0xFFFFBE0B),
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  _ResultRow(label: 'SCORE', value: '${hud.score}'),
                  const SizedBox(height: 8),
                  _ResultRow(label: 'HIGH SCORE', value: '${hud.highScore}'),
                  const SizedBox(height: 8),
                  _ResultRow(label: 'WAVE REACHED', value: '${hud.wave}'),
                  const SizedBox(height: 8),
                  _ResultRow(
                    label: 'ENEMIES DEFEATED',
                    value: '${hud.enemiesDefeated}',
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: game.startGame,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00F5D4),
                        foregroundColor: const Color(0xFF050714),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'PLAY AGAIN',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: game.returnToMenu,
                    child: const Text(
                      'MAIN MENU',
                      style: TextStyle(
                        color: Colors.white60,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.5,
                      ),
                    ),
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

class _ResultRow extends StatelessWidget {
  const _ResultRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white60,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.1,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}
