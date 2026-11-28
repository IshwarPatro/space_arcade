# Space Arcade

<p align="center">
  <img src="assets/images/app_icon.png" alt="Space Arcade Logo" width="128" />
</p>

<p align="center">
  <strong>A classic 16-bit retro pixel-art vertical spacecraft shooter built with Flutter & Flame.</strong>
</p>

## Download & Install

| Platform | Download | How to Install |
| :--- | :--- | :--- |
| **Android (APK)** | [Download Latest Android APK](https://github.com/IshwarPatro/space_arcade/releases/latest/download/space-arcade-android.apk) | Download the `.apk` on your Android phone, tap to open, and allow *Install unknown apps* if prompted. |
| **iOS (Unsigned IPA)** | [Download Latest iOS IPA](https://github.com/IshwarPatro/space_arcade/releases/latest/download/space-arcade-ios-unsigned.ipa) | Sideload the unsigned `.ipa` using **AltStore / Sideloadly**, or build directly to your iPhone via Xcode (`flutter run --release`). *(App Store / TestFlight coming in a future release.)* |

> Check the [Latest Release](https://github.com/IshwarPatro/space_arcade/releases/latest) or [All Releases](https://github.com/IshwarPatro/space_arcade/releases) page for version history and `.sha256` checksums.

---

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
