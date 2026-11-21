# Space Arcade — Technical Documentation & Architecture

## 1. Overview

**Space Arcade** (`spacecraftarcade`) is a classic vertical retro-pixel spacecraft shooter built with **Flutter** and the **Flame (`1.35.1`)** 2D game engine. It is designed mobile-first (touch-and-drag piloting with auto-cannons and haptic feedback), with keyboard controls (`WASD` / Arrow keys / `Esc`) included for desktop and web testing.

---

## 2. IP-FORGE Inspection & Verification Baseline

Verified with **IP-FORGE (`v0.2.0a1`)** against `spacecraftarcade` (`1.0.0+1`):

| Attribute | Detected Value |
| :--- | :--- |
| **Project Name** | `spacecraftarcade` (`1.0.0+1`) |
| **Dart SDK Constraint** | `^3.9.2` (Flutter SDK constraint: unspecified — recommended to pin before store release) |
| **State Management** | `native` (`ValueNotifier<HudSnapshot>` + Flame component state) |
| **Persistence / Cache** | `shared_preferences` (`ScoreRepository`) |
| **Enabled Platforms** | `android`, `ios`, `web`, `macos`, `windows`, `linux` |
| **Entry Point** | `lib/main.dart` |
| **Static Analysis (`analyze`)** | Passed (`0` issues) |
| **Unit & Widget Tests (`unit_widget`)** | Passed (`4/4` tests in `test/widget_test.dart`) |

Policy configuration lives in [`.ip-forge.yaml`](../.ip-forge.yaml) and runs automatically in GitHub Actions via [`.github/workflows/ip-forge-review.yml`](../.github/workflows/ip-forge-review.yml).

---

## 3. High-Level Architecture

```mermaid
flowchart TD
    Main["lib/main.dart\nSpaceArcadeApp & SpaceArcadeScreen"] --> GameWidget["Flame GameWidget"]
    Main --> CRT["CrtScanlinesOverlay"]
    GameWidget --> Game["SpaceArcadeGame\n(HasCollisionDetection, DragCallbacks, KeyboardEvents)"]
    GameWidget --> Overlays["Flutter Overlays\n(StartMenu, HUD, Pause, GameOver)"]
    Game -->|ValueNotifier<HudSnapshot>| Overlays
    Game --> Repo["ScoreRepository\n(shared_preferences)"]
    Game --> Components["Flame Components"]
    subgraph Components
        Stars["StarfieldComponent"]
        Player["PlayerShip"]
        Enemies["EnemyShip\n(Scout, Striker, Heavy, Boss)"]
        Rocks["Asteroid"]
        Bullets["PlayerBullet / EnemyBullet"]
        Pickups["PowerUpPickup"]
        FX["ExplosionEffect / FloatingScoreText"]
    end
    Player --> PixelArt["lib/game/pixel_art.dart\n(Crisp Pixel Matrix Renderer)"]
    Enemies --> PixelArt
    Rocks --> PixelArt
    Overlays --> ArcadeUI["lib/widgets/arcade_widgets.dart\n(ArcadeButton, ArcadePanel, PixelSpriteWidget)"]
```

---

## 4. Module Directory

### App Shell & UI
- **`lib/main.dart`**: Locks orientation to `portraitUp`, configures the dark arcade theme, mounts `GameWidget<SpaceArcadeGame>` with overlay builders, and layers the non-interactive `CrtScanlinesOverlay`.
- **`lib/widgets/arcade_widgets.dart`**: Reusable retro cabinet UI kit:
  - `ArcadeButton`: 3D beveled pixel button that depresses on tap with `HapticFeedback.selectionClick()`.
  - `ArcadeIconButton`: Square pixel-bordered button (e.g., HUD Pause).
  - `ArcadePanel`: Double-bordered arcade cabinet frame.
  - `PixelSpriteWidget`: Renders ASCII pixel sprite matrices inside Flutter widgets (title starfighter, pixel HUD hearts).
  - `BlinkingArcadeText` & `CrtScanlinesOverlay`: Classic cabinet polish.
- **`lib/overlays/`**:
  - `start_menu_overlay.dart`: `1UP` / `HI-SCORE` / `CR 01` header, pixel ship emblem, high-score/best-wave panel, `LAUNCH` button, power-up legend.
  - `hud_overlay.dart`: Zero-padded 6-digit score, high-score indicator, wave badge, pixel hearts, active power-up timers, segmented 20-bar boss HP bar, wave banners, pause button.
  - `pause_overlay.dart`: Pauses Flame engine (`pauseEngine()`), offers `RESUME`, `RESTART`, `MAIN MENU`.
  - `game_over_overlay.dart`: Displays run summary (`SCORE`, `HI-SCORE`, `WAVE`, `KILLS`, blinking `NEW HI-SCORE!` badge) with `PLAY AGAIN` and `MAIN MENU`.

### Game Engine & Entities
- **`lib/game/space_arcade_game.dart`**: Central `FlameGame` orchestrator managing:
  - `GamePhase` lifecycle (`menu` → `playing` ⇄ `paused` → `gameOver`).
  - Relative touch dragging (`onDragUpdate`) and keyboard input (`onKeyEvent`).
  - Wave progression (16s regular waves; every 3rd wave spawns a **Dreadnought Boss** and pauses regular spawns until defeated).
  - Combo multiplier scoring (`+5%` per consecutive kill up to 10x), screen shake, and haptics.
- **`lib/game/pixel_art.dart`**: Non-antialiased square-pixel sprite renderer (`drawPixelSprite`) and ASCII sprite matrices (`PixelSprites`).
- **`lib/game/components/`**:
  - `player_ship.dart`: 13×14 pixel starfighter with banking tilt, 2-frame pixel thruster, auto-fire (`0.21s` base / `0.105s` rapid), triple spread shot, octagonal pixel shield, and `1.65s` post-hit invulnerability.
  - `enemy_ship.dart`: Four archetypes (`scout`, `striker`, `heavy`, `boss`). Boss enters an enraged phase below 50% HP (faster horizontal sweep, 5-bolt fan spread, color pulse).
  - `asteroid.dart`: Rotating pixelated asteroids with hit flash and HP scaling.
  - `bullet.dart`: Stepped pixel laser bolts (`PlayerBullet`) and diamond plasma pellets (`EnemyBullet`).
  - `power_up.dart`: Blinking pixel pickup crates (`RAPID`, `SPREAD`, `SHIELD`, `REPAIR`).
  - `explosion.dart`: Square pixel debris bursts (`ParticleSystemComponent`), pixel shockwave rings, and `PressStart2P` floating score popups.
  - `starfield_component.dart`: 3-layer parallax square-pixel starfield with twinkling 5-pixel cross stars.

### State & Persistence
- **`lib/models/game_state.dart`**: `GamePhase`, `EnemyType`, `PowerUpType` (with `PowerUpMeta`), and immutable `HudSnapshot`.
- **`lib/services/score_repository.dart`**: Persists `space_arcade_high_score` and `space_arcade_best_wave` locally via `shared_preferences`.

---

## 5. Known Gaps & Technical Debt

Identified during code review and IP-FORGE inspection:

1. **No Audio Yet**: No sound effects or chiptune BGM (`flame_audio` not yet integrated).
2. **Release Identifiers & Signing**: `android/app/build.gradle.kts` still uses placeholder `applicationId = "com.example.spacecraftarcade"` and debug signing for release builds; iOS bundle ID and custom pixel app icons are still default Flutter assets.
3. **Test Coverage Depth**: Currently `4` unit/widget tests in `test/widget_test.dart` covering `ScoreRepository`, `HudSnapshot`, and Start Menu → HUD transition. Missing tests for collision/scoring logic, pause/resume/game-over flows, and boss wave spawning.
4. **Flutter SDK Constraint**: `pubspec.yaml` specifies `sdk: ^3.9.2` without an explicit `flutter:` constraint.
5. **Performance Optimization Opportunity**: `FloatingScoreText` and `PowerUpPickup` instantiate a `TextPainter` on every `render()` call; caching the laid-out `TextPainter` in `onLoad()` will reduce per-frame GC allocations on older Android devices.
