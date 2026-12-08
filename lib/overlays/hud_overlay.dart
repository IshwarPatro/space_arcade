import 'package:flutter/material.dart';

import '../game/pixel_art.dart';
import '../game/space_arcade_game.dart';
import '../models/game_state.dart';
import '../widgets/arcade_widgets.dart';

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
              // Top retro HUD bar
              Positioned(
                top: 8,
                left: 12,
                right: 12,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 1UP Score & HI-SCORE
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '1UP',
                                style: arcadeTextStyle(
                                  fontSize: 8,
                                  color: ArcadeColors.cyan,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                hud.score.toString().padLeft(6, '0'),
                                style: arcadeTextStyle(
                                  fontSize: 15,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'HI ${hud.highScore}',
                                style: arcadeTextStyle(
                                  fontSize: 8,
                                  color: hud.isNewHighScore
                                      ? ArcadeColors.gold
                                      : Colors.white54,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Wave badge & Pixel Hearts
                        Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: ArcadeColors.panelBg.withValues(
                                  alpha: 0.9,
                                ),
                                border: Border.all(
                                  color: ArcadeColors.cyan,
                                  width: 2,
                                ),
                              ),
                              child: Text(
                                'WAVE ${hud.wave}',
                                style: arcadeTextStyle(
                                  fontSize: 9,
                                  color: ArcadeColors.cyan,
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              hud.selectedTerrain.label,
                              style: arcadeTextStyle(
                                fontSize: 6,
                                color: hud.selectedTerrain.accentColor,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: List.generate(
                                hud.maxLives,
                                (index) {
                                  final active = index < hud.lives;
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 2,
                                    ),
                                    child: PixelSpriteWidget(
                                      rows: PixelSprites.heart,
                                      palette: {
                                        'H': active
                                            ? ArcadeColors.magenta
                                            : Colors.white12,
                                      },
                                      pixelSize: 2.2,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                        // Square pixel Pause button
                        Expanded(
                          child: Align(
                            alignment: Alignment.topRight,
                            child: ArcadeIconButton(
                              onPressed: game.pauseGame,
                              tooltip: 'Pause',
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 4,
                                    height: 14,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 4),
                                  Container(
                                    width: 4,
                                    height: 14,
                                    color: Colors.white,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    // Active power-ups
                    if (hud.hasGoldenShield ||
                        hud.hasShield ||
                        hud.hasGoldenRotate ||
                        hud.redRotateRemaining > 0 ||
                        hud.rapidFireRemaining > 0 ||
                        hud.tripleShotRemaining > 0) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        alignment: WrapAlignment.center,
                        children: [
                          if (hud.hasGoldenShield)
                            _ArcadePowerChip(
                              type: PowerUpType.goldenShield,
                              label:
                                  'GOLD SHIELD ${(hud.goldenShieldFraction * 100).round()}%',
                            ),
                          if (hud.hasShield)
                            const _ArcadePowerChip(
                              type: PowerUpType.shield,
                              label: 'SHIELD',
                            ),
                          if (hud.hasGoldenRotate)
                            const _ArcadePowerChip(
                              type: PowerUpType.goldenRotate,
                              label: 'GOLD ROTATE',
                            ),
                          if (hud.redRotateRemaining > 0)
                            _ArcadePowerChip(
                              type: PowerUpType.redRotate,
                              label:
                                  'RED ROTATE ${hud.redRotateRemaining.ceil()}S',
                            ),
                          if (hud.rapidFireRemaining > 0)
                            _ArcadePowerChip(
                              type: PowerUpType.rapidFire,
                              label: 'RAPID ${hud.rapidFireRemaining.ceil()}S',
                            ),
                          if (hud.tripleShotRemaining > 0)
                            _ArcadePowerChip(
                              type: PowerUpType.tripleShot,
                              label:
                                  'SPREAD ${hud.tripleShotRemaining.ceil()}S',
                            ),
                        ],
                      ),
                    ],
                    // Segmented retro Boss HP bar
                    if (hud.bossHealthFraction != null) ...[
                      const SizedBox(height: 10),
                      _RetroBossHealthBar(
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
                    child: ArcadePanel(
                      borderColor: hud.waveBannerText!.contains('BOSS')
                          ? ArcadeColors.magenta
                          : ArcadeColors.cyan,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 22,
                        vertical: 14,
                      ),
                      child: Text(
                        hud.waveBannerText!,
                        textAlign: TextAlign.center,
                        style: arcadeTextStyle(
                          fontSize: 15,
                          color: hud.waveBannerText!.contains('BOSS')
                              ? ArcadeColors.gold
                              : Colors.white,
                          letterSpacing: 2,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ),
                ),
              // Bottom Overdrive / Nova Blast bar & Combo badge
              Positioned(
                left: 14,
                right: 14,
                bottom: 12,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // Overdrive charge meter
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (hud.combo >= 3) ...[
                          Text(
                            '${hud.combo}X COMBO',
                            style: arcadeTextStyle(
                              fontSize: 8,
                              color: ArcadeColors.gold,
                            ),
                          ),
                          const SizedBox(height: 4),
                        ],
                        Text(
                          hud.overdriveReady ? 'NOVA READY!' : 'OVERDRIVE',
                          style: arcadeTextStyle(
                            fontSize: 7,
                            color: hud.overdriveReady
                                ? ArcadeColors.gold
                                : Colors.white60,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          width: 124,
                          height: 10,
                          padding: const EdgeInsets.all(1.5),
                          decoration: BoxDecoration(
                            color: ArcadeColors.bg,
                            border: Border.all(
                              color: hud.overdriveReady
                                  ? ArcadeColors.gold
                                  : ArcadeColors.cyan,
                              width: 2,
                            ),
                          ),
                          child: FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: hud.overdriveCharge.clamp(0.0, 1.0),
                            child: Container(
                              color: hud.overdriveReady
                                  ? ArcadeColors.gold
                                  : hud.selectedSkin.accentColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    // Tactile NUKE & NOVA Blast buttons side-by-side
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (hud.nukeCount > 0) ...[
                          ArcadeButton(
                            label: hud.nukeCount > 1
                                ? 'NUKE x${hud.nukeCount}'
                                : 'NUKE',
                            onPressed: game.releaseNuke,
                            color: const Color(0xFFFF4D00),
                            textColor: Colors.white,
                            width: 108,
                            height: 40,
                            fontSize: 10,
                          ),
                          if (hud.overdriveReady) const SizedBox(width: 8),
                        ],
                        if (hud.overdriveReady)
                          ArcadeButton(
                            label: 'NOVA',
                            onPressed: game.triggerNovaBlast,
                            color: ArcadeColors.gold,
                            textColor: ArcadeColors.bg,
                            width: 96,
                            height: 40,
                            fontSize: 11,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ArcadePowerChip extends StatelessWidget {
  const _ArcadePowerChip({
    required this.type,
    required this.label,
  });

  final PowerUpType type;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: ArcadeColors.panelBg.withValues(alpha: 0.92),
        border: Border.all(color: type.color, width: 2),
      ),
      child: Text(
        label,
        style: arcadeTextStyle(
          fontSize: 7,
          color: type.color,
        ),
      ),
    );
  }
}

class _RetroBossHealthBar extends StatelessWidget {
  const _RetroBossHealthBar({
    required this.name,
    required this.fraction,
  });

  final String name;
  final double fraction;

  @override
  Widget build(BuildContext context) {
    const segments = 20;
    final filled = (fraction.clamp(0.0, 1.0) * segments).ceil();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'BOSS: $name',
          style: arcadeTextStyle(
            fontSize: 9,
            color: ArcadeColors.magenta,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: ArcadeColors.bg,
            border: Border.all(color: ArcadeColors.magenta, width: 2),
          ),
          child: Row(
            children: List.generate(segments, (i) {
              final active = i < filled;
              return Expanded(
                child: Container(
                  height: 10,
                  margin: const EdgeInsets.symmetric(horizontal: 1),
                  color: active
                      ? (fraction < 0.5
                          ? ArcadeColors.gold
                          : ArcadeColors.magenta)
                      : Colors.white10,
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}
