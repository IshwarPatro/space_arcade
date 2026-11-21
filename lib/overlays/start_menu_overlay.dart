import 'package:flutter/material.dart';

import '../game/pixel_art.dart';
import '../game/space_arcade_game.dart';
import '../models/game_state.dart';
import '../widgets/arcade_widgets.dart';

class StartMenuOverlay extends StatelessWidget {
  const StartMenuOverlay({super.key, required this.game});

  static const String id = 'start_menu';

  final SpaceArcadeGame game;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          child: ValueListenableBuilder<HudSnapshot>(
            valueListenable: game.hudNotifier,
            builder: (context, hud, _) {
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Top arcade cabinet header bar
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '1UP',
                        style: arcadeTextStyle(
                          fontSize: 10,
                          color: ArcadeColors.magenta,
                        ),
                      ),
                      Text(
                        'HI-SCORE ${hud.highScore.toString().padLeft(6, '0')}',
                        style: arcadeTextStyle(
                          fontSize: 10,
                          color: ArcadeColors.gold,
                        ),
                      ),
                      Text(
                        'CR 01',
                        style: arcadeTextStyle(
                          fontSize: 10,
                          color: ArcadeColors.cyan,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 36),
                  // Pixel starfighter emblem
                  const PixelSpriteWidget(
                    rows: PixelSprites.playerShip,
                    palette: PixelSprites.playerPalette,
                    pixelSize: 5.5,
                  ),
                  const SizedBox(height: 22),
                  // Retro drop-shadow title
                  Text(
                    'SPACE',
                    style: arcadeTextStyle(
                      fontSize: 34,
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
                  const SizedBox(height: 8),
                  Text(
                    'ARCADE',
                    style: arcadeTextStyle(
                      fontSize: 34,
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
                  const SizedBox(height: 18),
                  BlinkingArcadeText(
                    text: 'DRAG TO PILOT - AUTO FIRE',
                    style: arcadeTextStyle(
                      fontSize: 9,
                      color: ArcadeColors.gold,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 26),
                  // Retro records cabinet frame
                  ArcadePanel(
                    borderColor: ArcadeColors.cyan,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _ArcadeStatTile(
                          label: 'HI-SCORE',
                          value: '${hud.highScore}',
                          valueColor: ArcadeColors.gold,
                        ),
                        Container(
                          width: 2,
                          height: 36,
                          margin: const EdgeInsets.symmetric(horizontal: 20),
                          color: ArcadeColors.cyan.withValues(alpha: 0.35),
                        ),
                        _ArcadeStatTile(
                          label: 'MAX WAVE',
                          value: '${hud.bestWave}',
                          valueColor: ArcadeColors.cyan,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),
                  // Chunky 3D tactile arcade START button
                  ArcadeButton(
                    label: 'LAUNCH',
                    onPressed: game.startGame,
                    color: ArcadeColors.cyan,
                    textColor: ArcadeColors.bg,
                    width: 240,
                    height: 54,
                    fontSize: 16,
                  ),
                  const SizedBox(height: 28),
                  // Pixel power-up legend badges
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: PowerUpType.values
                        .map(
                          (type) => Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: ArcadeColors.panelBg,
                              border: Border.all(
                                color: type.color,
                                width: 2,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(type.icon, size: 13, color: type.color),
                                const SizedBox(width: 5),
                                Text(
                                  type.label,
                                  style: arcadeTextStyle(
                                    fontSize: 8,
                                    color: type.color,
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

class _ArcadeStatTile extends StatelessWidget {
  const _ArcadeStatTile({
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
          style: arcadeTextStyle(
            fontSize: 8,
            color: Colors.white60,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: arcadeTextStyle(
            fontSize: 16,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}
