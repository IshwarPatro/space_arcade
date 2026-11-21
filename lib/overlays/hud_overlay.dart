import 'package:flutter/material.dart';

import '../game/space_arcade_game.dart';
import '../models/game_state.dart';

class HudOverlay extends StatelessWidget {
  const HudOverlay({super.key, required this.game});

  static const String id = 'hud';

  final SpaceArcadeGame game;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ValueListenableBuilder<HudSnapshot>(
        valueListenable: game.hudNotifier,
        builder: (context, hud, _) {
          return Stack(
            children: [
              // Top bar
              Positioned(
                top: 8,
                left: 14,
                right: 14,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Score & High score
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${hud.score}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 26,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.2,
                                  height: 1.0,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'BEST ${hud.highScore}',
                                style: TextStyle(
                                  color: hud.isNewHighScore
                                      ? const Color(0xFFFFBE0B)
                                      : Colors.white60,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.1,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Wave & Lives
                        Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0x660F172A),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: const Color(0xFF00F5D4)
                                      .withValues(alpha: 0.5),
                                ),
                              ),
                              child: Text(
                                'WAVE ${hud.wave}',
                                style: const TextStyle(
                                  color: Color(0xFF00F5D4),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.3,
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: List.generate(
                                hud.maxLives,
                                (index) {
                                  final active = index < hud.lives;
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 1.5,
                                    ),
                                    child: Icon(
                                      active
                                          ? Icons.favorite
                                          : Icons.favorite_border,
                                      size: 16,
                                      color: active
                                          ? const Color(0xFFFF4D6D)
                                          : Colors.white24,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                        // Pause button
                        Expanded(
                          child: Align(
                            alignment: Alignment.topRight,
                            child: IconButton(
                              onPressed: game.pauseGame,
                              tooltip: 'Pause',
                              style: IconButton.styleFrom(
                                backgroundColor: const Color(0x660F172A),
                                side: const BorderSide(color: Colors.white24),
                              ),
                              icon: const Icon(
                                Icons.pause_rounded,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    // Active power-ups row
                    if (hud.hasShield ||
                        hud.rapidFireRemaining > 0 ||
                        hud.tripleShotRemaining > 0) ...[
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (hud.hasShield)
                            const _PowerUpChip(
                              type: PowerUpType.shield,
                              label: 'SHIELD',
                            ),
                          if (hud.rapidFireRemaining > 0)
                            _PowerUpChip(
                              type: PowerUpType.rapidFire,
                              label:
                                  'RAPID ${hud.rapidFireRemaining.ceil()}s',
                            ),
                          if (hud.tripleShotRemaining > 0)
                            _PowerUpChip(
                              type: PowerUpType.tripleShot,
                              label:
                                  'SPREAD ${hud.tripleShotRemaining.ceil()}s',
                            ),
                        ],
                      ),
                    ],
                    // Boss health bar
                    if (hud.bossHealthFraction != null) ...[
                      const SizedBox(height: 10),
                      _BossHealthBar(
                        name: hud.bossName ?? 'DREADNOUGHT',
                        fraction: hud.bossHealthFraction!,
                      ),
                    ],
                  ],
                ),
              ),
              // Wave announcement banner
              if (hud.waveBannerText != null)
                IgnorePointer(
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xAA050714),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFF00F5D4).withValues(alpha: 0.7),
                          width: 1.5,
                        ),
                      ),
                      child: Text(
                        hud.waveBannerText!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 3.0,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _PowerUpChip extends StatelessWidget {
  const _PowerUpChip({
    required this.type,
    required this.label,
  });

  final PowerUpType type;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: type.color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: type.color.withValues(alpha: 0.7)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(type.icon, size: 13, color: type.color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: type.color,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    );
  }
}

class _BossHealthBar extends StatelessWidget {
  const _BossHealthBar({
    required this.name,
    required this.fraction,
  });

  final String name;
  final double fraction;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          name,
          style: const TextStyle(
            color: Color(0xFFFF006E),
            fontSize: 11,
            fontWeight: FontWeight.w900,
            letterSpacing: 2.0,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          height: 10,
          width: double.infinity,
          decoration: BoxDecoration(
            color: const Color(0x880F172A),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: const Color(0xFFFF006E).withValues(alpha: 0.7),
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: fraction.clamp(0.0, 1.0),
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFFF006E), Color(0xFFFFBE0B)],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
