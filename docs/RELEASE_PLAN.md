# Space Arcade — Release Plan

> **Target Platforms:** Android (Google Play) & iOS (App Store / TestFlight)  
> **Quality Gate:** IP-FORGE (`forge check`) + Flutter Analyzer + Widget/Game Tests

---

## Release Roadmap

```mermaid
flowchart LR
    V10RC["v1.0.0-rc.1\nStore Prep & QA\n(Week 1)"] --> V10["v1.0.0\nPublic Mobile Launch\n(Week 2)"]
    V10 --> V11["v1.1.0\n8-Bit Audio & Hangar\n(Weeks 3–4)"]
    V11 --> V12["v1.2.0\nLeaderboards & Modes\n(Weeks 5–6)"]
```

---

## Milestone 1: `v1.0.0-rc.1` — Production Readiness & Store Prep (Week 1)

**Goal:** Resolve all store blockers, harden gameplay tests, and optimize mobile frame pacing.

### Deliverables
1. **App Identity & Store Branding**
   - Replace `com.example.spacecraftarcade` in `android/app/build.gradle.kts` (and iOS `PRODUCT_BUNDLE_IDENTIFIER`) with a unique reverse-domain ID (e.g., `com.ishwarpatro.spacearcade`).
   - Set display name to **Space Arcade** in `AndroidManifest.xml` and `ios/Runner/Info.plist`.
   - Design and generate a retro pixel-art app icon and dark `#040612` splash screen for Android & iOS.
2. **Release Signing & SDK Pinning**
   - Configure Android release keystore (`key.properties`, kept out of Git) and remove debug signing fallback from `buildTypes.release`.
   - Configure iOS signing team and provisioning profiles in Xcode.
   - Pin `flutter:` constraint in `pubspec.yaml`.
3. **Performance & Stability Polish**
   - Cache `TextPainter` instances in `FloatingScoreText` and `PowerUpPickup` to eliminate per-frame text layout allocations.
   - Add lifecycle pause handling (`WidgetsBindingObserver` pausing the game when the app moves to background).
4. **Expanded Automated Test Suite**
   - Add unit/game tests for wave progression, boss spawning on Wave 3, shield absorption, power-up timers, and game-over high-score persistence.
   - Add widget tests for Pause → Resume, Pause → Restart, and Game Over → Play Again flows.

### Exit Gate
- `forge check .` exits `0` (`analyze` + `unit_widget` green in CI).
- `flutter build appbundle --release` and `flutter build ipa --release` succeed cleanly.
- Verified 60 FPS on at least one physical Android device and one iOS device.

---

## Milestone 2: `v1.0.0` — Public Mobile Release (Week 2)

**Goal:** Ship Space Arcade to Google Play Internal/Production tracks and Apple TestFlight / App Store.

### Deliverables
1. **Store Listings & Compliance**
   - Capture portrait gameplay screenshots (Start Menu, Wave combat, Boss Battle, Game Over) and a 30-second gameplay preview video.
   - Publish a simple Privacy Policy (no personal data collected; local `shared_preferences` only) and complete Play Store / App Store data safety declarations.
2. **Staged Rollout**
   - Upload signed `.aab` to Google Play Internal Testing -> Closed Beta -> Production (20% → 100% staged rollout).
   - Upload signed `.ipa` to TestFlight -> App Store Review.
3. **GitHub Release**
   - Tag `v1.0.0` on `main` with release notes and attached IP-FORGE verification report.

### Exit Gate
- Zero crash-on-launch reports during 48-hour internal/TestFlight soak test.
- Store approvals completed on both platforms.

---

## Milestone 3: `v1.1.0` — Retro Chiptune Audio & Progression (Weeks 3–4)

**Goal:** Elevate arcade feel and replayability.

### Deliverables
- **8-Bit Sound Engine (`flame_audio`)**: Laser pew, enemy hit, boss alarm, explosion crunch, power-up chime, and looping chiptune BGM with a mute toggle in HUD & Pause menu (persisted via `shared_preferences`).
- **Unlockable Ships / Hangar**: Unlock 2–3 additional pixel-art starfighters (e.g., Speedster, Heavy Tank) using cumulative score milestones.
- **Additional Enemy & Boss Patterns**: Aimed sniper drones and Phase-2 boss laser beam telegraph.

### Exit Gate
- Audio mute preference persists across restarts; no audio focus bugs on app backgrounding; `forge check .` green.

---

## Milestone 4: `v1.2.0` — Replayability & Social Competition (Weeks 5–6)

**Goal:** Drive retention with competitive arcade features.

### Deliverables
- **Local Arcade High-Score Table**: Classic 3-letter arcade initials (`AAA`) with Top-10 local leaderboard.
- **Daily Seeded Challenge Mode**: Fixed RNG seed per day so players compete on identical waves.
- **Optional Cloud Leaderboards**: Google Play Games Services / Apple Game Center integration.

---

## Pre-Release Checklist (`v1.0.0`)

- [ ] Unique Android `applicationId` and iOS `CFBundleIdentifier` configured
- [ ] Release signing configured (no debug keys in release builds)
- [ ] Custom pixel-art app icon and splash screen generated
- [ ] App auto-pauses when backgrounded (`AppLifecycleState.paused`)
- [ ] `TextPainter` caching applied in `FloatingScoreText` and `PowerUpPickup`
- [ ] Test coverage expanded to Pause, Game Over, Boss wave, and collision paths
- [ ] IP-FORGE CI workflow (`.github/workflows/ip-forge-review.yml`) passing on `main`
- [ ] Store screenshots, descriptions, and privacy policy ready
- [ ] Tag `v1.0.0` and deploy to Google Play & TestFlight / App Store
