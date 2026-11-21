# Space Arcade

A classic vertical retro-pixel spacecraft arcade shooter built with Flutter and the [Flame](https://flame-engine.org/) 2D game engine.

## Features

- **8-Bit / 16-Bit Pixel Aesthetic**: Crisp pixel-art sprites, `Press Start 2P` arcade typography, tactile 3D beveled arcade buttons, pixel hearts, segmented boss health bar, and subtle CRT scanlines.
- **Touch & Drag Controls**: Smooth mobile-first spacecraft piloting with auto-fire cannons and haptic feedback (plus `WASD` / Arrow / `Esc` keyboard support for desktop & web).
- **Enemy Waves & Boss Battles**: Scout, Striker, and Heavy enemy archetypes, rotating pixel asteroids, progressive wave speed, and multi-phase **Dreadnought Boss** battles every 3rd wave.
- **Power-Ups**: Rapid Fire (`RAPID`), Triple Spread Shot (`SPREAD`), Energy Shield (`SHIELD`), and Hull Repair (`REPAIR`).
- **High-Score Persistence**: Local high score and best wave tracking via `shared_preferences`.

## Documentation

- [Technical Architecture & Code Review](docs/ARCHITECTURE.md)
- [Mobile Release Plan (`v1.0.0` → `v1.2.0`)](docs/RELEASE_PLAN.md)
- [IP-FORGE Policy](.ip-forge.yaml) & [CI Workflow](.github/workflows/ip-forge-review.yml)

## Getting Started

```bash
flutter pub get
flutter run
```

## Verification & IP-FORGE Checks

Run Flutter checks directly:

```bash
flutter analyze
flutter test
```

Or run the full **IP-FORGE** review policy locally:

```bash
pip install "git+https://github.com/IshwarPatro/IP-FORGE.git@v0.2.0a1"
forge doctor .
forge inspect .
forge check . --markdown
```
