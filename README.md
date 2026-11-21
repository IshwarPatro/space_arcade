# Space Arcade

A classic vertical spacecraft arcade shooter built with Flutter and the [Flame](https://flame-engine.org/) 2D game engine.

## Features

- **Touch & Drag Controls**: Smooth mobile-first spacecraft piloting with auto-fire and tap/drag maneuverability (plus keyboard support for desktop/web testing).
- **Enemy Waves & Asteroids**: Multiple enemy archetypes (Scout, Zig-Zag Fighter, Heavy Gunship), tumbling asteroids, and progressive wave difficulty.
- **Boss Battles**: Periodic boss encounters with multi-phase attack patterns and boss health bar.
- **Power-Ups**: Rapid Fire, Triple Spread Shot, Energy Shield, and Hull Repair drops.
- **High-Score Persistence**: Local high score and best wave tracking via `shared_preferences`.
- **Visual Polish**: Multi-layer parallax starfield, thruster particles, explosion bursts, screen shake, and arcade HUD overlays.

## Getting Started

```bash
flutter pub get
flutter run
```

## Testing

```bash
flutter analyze
flutter test
```
