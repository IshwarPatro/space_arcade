import 'package:flutter/material.dart';

import '../game/space_arcade_game.dart';
import '../models/game_state.dart';

class StartMenuOverlay extends StatelessWidget {
  const StartMenuOverlay({super.key, required this.game});

  static const String id = 'start_menu';

  final SpaceArcadeGame game;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: ValueListenableBuilder<HudSnapshot>(
            valueListenable: game.hudNotifier,
            builder: (context, hud, _) {
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.rocket_launch_rounded,
                    size: 64,
                    color: Color(0xFF00F5D4),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'SPACE',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 44,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 8,
                      height: 1.0,
                    ),
                  ),
                  const Text(
                    'ARCADE',
                    style: TextStyle(
                      color: Color(0xFF00F5D4),
                      fontSize: 44,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 8,
                      height: 1.05,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Drag anywhere to pilot. Auto-cannons engaged.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 28),
                  // Records card
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0x880F172A),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFF38BDF8).withValues(alpha: 0.35),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _StatTile(
                          label: 'HIGH SCORE',
                          value: '${hud.highScore}',
                          valueColor: const Color(0xFFFFBE0B),
                        ),
                        Container(
                          width: 1,
                          height: 30,
                          margin: const EdgeInsets.symmetric(horizontal: 22),
                          color: Colors.white12,
                        ),
                        _StatTile(
                          label: 'BEST WAVE',
                          value: '${hud.bestWave}',
                          valueColor: const Color(0xFF00F5D4),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 34),
                  SizedBox(
                    width: 220,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: game.startGame,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00F5D4),
                        foregroundColor: const Color(0xFF050714),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 10,
                        shadowColor:
                            const Color(0xFF00F5D4).withValues(alpha: 0.55),
                      ),
                      child: const Text(
                        'LAUNCH',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 3,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  // Power-up legend
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: PowerUpType.values
                        .map(
                          (type) => Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0x660F172A),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: type.color.withValues(alpha: 0.45),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(type.icon, size: 14, color: type.color),
                                const SizedBox(width: 5),
                                Text(
                                  type.label,
                                  style: TextStyle(
                                    color: type.color,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white54,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: valueColor,
            fontSize: 22,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}
