import 'dart:math';

import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/game_state.dart';
import '../overlays/game_over_overlay.dart';
import '../overlays/hud_overlay.dart';
import '../overlays/pause_overlay.dart';
import '../overlays/start_menu_overlay.dart';
import '../services/score_repository.dart';
import 'components/asteroid.dart';
import 'components/bullet.dart';
import 'components/enemy_ship.dart';
import 'components/explosion.dart';
import 'components/player_ship.dart';
import 'components/power_up.dart';
import 'components/starfield_component.dart';

class SpaceArcadeGame extends FlameGame
    with HasCollisionDetection, DragCallbacks, KeyboardEvents {
  SpaceArcadeGame({ScoreRepository? scoreRepository})
      : _scoreRepository = scoreRepository ?? ScoreRepository();

  final ScoreRepository _scoreRepository;
  final Random _rng = Random();

  final ValueNotifier<HudSnapshot> hudNotifier =
      ValueNotifier<HudSnapshot>(const HudSnapshot());

  GamePhase phase = GamePhase.menu;

  late final PlayerShip _player;
  final Set<LogicalKeyboardKey> _pressedKeys = {};

  double _enemySpawnTimer = 0;
  double _asteroidSpawnTimer = 0;
  double _waveTimer = 0;
  double _waveBannerTimer = 0;
  double _shakeTimer = 0;
  double _shakeIntensity = 0;
  bool _bossActive = false;
  bool _initialCthulhuSpawned = false;
  bool _wave1SeraphSpawned = false;
  bool _goldenShieldDroppedForWave = false;
  bool _redRotateDroppedForWave = false;
  int _heavyLaserBlockIndex = -1;
  int? _heavyLaserScheduledWave;
  int _seraphBlockIndex = -1;
  int? _seraphScheduledWave;
  final List<BossVariant> _bossDeck = [];

  int _score = 0;
  int _highScore = 0;
  int _bestWave = 1;
  int _wave = 1;
  int _lives = 3;
  int _enemiesDefeated = 0;
  int _combo = 0;
  double _overdriveCharge = 0.0;
  int _nukeCount = 0;
  bool _isNewHighScore = false;
  ShipSkin _selectedSkin = ShipSkin.vanguard;
  SpaceTerrain _selectedTerrain = SpaceTerrain.deepNebula;
  SpaceTerrain _activeTerrain = SpaceTerrain.deepNebula;

  static const int _maxLives = 5;
  static const double _waveDuration = 16.0;

  ShipSkin get selectedSkin => _selectedSkin;
  SpaceTerrain get selectedTerrain => _selectedTerrain;
  SpaceTerrain get activeTerrain => _activeTerrain;

  Vector2 get playerPosition =>
      _player.isMounted ? _player.position : Vector2(size.x / 2, size.y - 110);

  EnemyShip? findActiveBoss() {
    for (final child in children) {
      if (child is EnemyShip &&
          child.isMounted &&
          (child.type == EnemyType.boss ||
              child.type == EnemyType.cthulhu ||
              child.type == EnemyType.seraphGod)) {
        return child;
      }
    }
    return null;
  }

  void damagePlayerFromSonicBlast() {
    if (_player.isMounted) {
      _player.hitBySonicBlast();
    }
  }

  void applyLaserBeamDamage({
    required double centerX,
    required double halfWidth,
    required double maxY,
    required int damage,
  }) {
    for (final child in children.toList()) {
      if (child is EnemyShip && child.isMounted) {
        final enemyHalfW = child.size.x * 0.45;
        if (child.position.y < maxY &&
            child.position.y > -10 &&
            (child.position.x - centerX).abs() <= halfWidth + enemyHalfW) {
          child.applyDirectDamage(damage);
        }
      } else if (child is Asteroid && child.isMounted) {
        if (child.position.y < maxY &&
            child.position.y > -10 &&
            (child.position.x - centerX).abs() <= halfWidth + child.radius) {
          child.hp -= damage;
          if (child.hp <= 0) {
            onAsteroidDestroyed(
              child.position.clone(),
              child.scoreValue,
              child.radius,
            );
            child.removeFromParent();
          }
        }
      }
    }
  }

  BossVariant _drawShuffledBoss() {
    if (_bossDeck.isEmpty) {
      _bossDeck
        ..addAll(BossVariant.values)
        ..shuffle(_rng);
    }
    return _bossDeck.removeLast();
  }

  void addNukeCharge() {
    _nukeCount++;
    _emitHud();
  }

  void releaseNuke() {
    if (phase != GamePhase.playing || _nukeCount <= 0 || !_player.isMounted) {
      return;
    }
    _nukeCount--;
    HapticFeedback.mediumImpact();
    add(NukeMissile(position: _player.position - Vector2(0, _player.size.y * 0.5)));
    _emitHud();
  }

  void triggerHeavyLaserWaveClear() {
    if (phase != GamePhase.playing) return;
    triggerShake(intensity: 13, duration: 0.55);
    HapticFeedback.heavyImpact();
    add(HeavyLaserSweepEffect(viewportSize: size.clone()));

    // Clear every enemy, asteroid, and enemy bullet on the wave
    for (final child in children.toList()) {
      if (child is EnemyBullet || child is SonicBlastBeam) {
        child.removeFromParent();
      } else if (child is Asteroid) {
        onAsteroidDestroyed(
          child.position.clone(),
          child.scoreValue,
          child.radius,
        );
        child.removeFromParent();
      } else if (child is EnemyShip) {
        onEnemyDestroyed(child);
        child.removeFromParent();
      }
    }

    _bossActive = false;
    _waveTimer = 0;
    _advanceWave();
    _showWaveBanner('HEAVY LASER!\nWAVE $_wave');
  }

  void applyRedRotateSweep(Vector2 center, double radius) {
    for (final child in children.toList()) {
      if (child is EnemyBullet &&
          child.isMounted &&
          child.position.distanceTo(center) <= radius) {
        child.removeFromParent();
      } else if (child is EnemyShip &&
          child.isMounted &&
          child.position.distanceTo(center) <= radius + child.size.x * 0.4) {
        child.applyDirectDamage(1);
      } else if (child is Asteroid &&
          child.isMounted &&
          child.position.distanceTo(center) <= radius + child.radius) {
        child.hp -= 1;
        if (child.hp <= 0) {
          onAsteroidDestroyed(
            child.position.clone(),
            child.scoreValue,
            child.radius,
          );
          child.removeFromParent();
        }
      }
    }
  }

  /// Golden Rotate counters incoming boss/enemy projectiles ONLY (never damages bosses).
  void applyGoldenRotateCounter(Vector2 center, double radius) {
    for (final child in children.toList()) {
      if (child is EnemyBullet &&
          child.isMounted &&
          child.position.distanceTo(center) <= radius) {
        spawnExplosion(
          child.position.clone(),
          color: const Color(0xFFFFD700),
          radius: 14,
          particleCount: 6,
        );
        child.removeFromParent();
      }
    }
  }

  void onNukeDetonated(Vector2 pos, {required bool hitBoss}) {
    triggerShake(intensity: 14, duration: 0.55);
    HapticFeedback.heavyImpact();
    add(NukeAnimationEffect(position: pos, viewportSize: size.clone()));
    add(
      FloatingScoreText(
        position: pos - Vector2(0, 28),
        text: hitBoss ? '-50% NUKE!' : 'NUKE BLAST!',
        color: const Color(0xFFFFBE0B),
      ),
    );
    if (!hitBoss) {
      for (final child in children.toList()) {
        if (child is EnemyShip &&
            child.isMounted &&
            child.position.distanceTo(pos) < 160) {
          child.applyDirectDamage(10);
        } else if (child is Asteroid &&
            child.isMounted &&
            child.position.distanceTo(pos) < 160) {
          child.destroyFromCollision();
        }
      }
    }
  }

  Vector2? findNearestEnemyPosition(Vector2 from) {
    Vector2? nearest;
    var bestDist2 = double.infinity;
    for (final child in children) {
      if (child is EnemyShip && child.isMounted && child.position.y > -10) {
        final d2 = child.position.distanceToSquared(from);
        if (d2 < bestDist2) {
          bestDist2 = d2;
          nearest = child.position;
        }
      }
    }
    return nearest;
  }

  int goldenShieldDurabilityForUpcomingCthulhu() {
    final nextCthulhuWave = _wave % 10 == 0
        ? _wave
        : ((_wave ~/ 10) + 1) * 10;
    final bossHp = EnemyShip.cthulhuHpForWave(nextCthulhuWave);
    return max(1, (bossHp * 0.70).round());
  }

  void onCthulhuReached30Percent() {
    if (_player.isMounted && _player.hasGoldenShield) {
      _player.expireGoldenShield();
      _showWaveBanner('GOLDEN SHIELD FADED!');
    }
  }

  void onGoldenShieldBroken(
    Vector2 pos, {
    bool expiredByBossThreshold = false,
  }) {
    triggerShake(intensity: 7, duration: 0.25);
    HapticFeedback.mediumImpact();
    spawnExplosion(
      pos,
      color: const Color(0xFFFFD700),
      radius: 48,
      particleCount: 28,
    );
    if (!expiredByBossThreshold) {
      add(
        FloatingScoreText(
          position: pos - Vector2(0, 26),
          text: 'SHIELD SHATTERED!',
          color: const Color(0xFFFFD700),
        ),
      );
    }
  }

  void triggerNovaBlast() {
    if (phase != GamePhase.playing || _overdriveCharge < 1.0) return;
    _overdriveCharge = 0.0;
    triggerShake(intensity: 11, duration: 0.4);
    HapticFeedback.heavyImpact();

    final origin = playerPosition.clone();
    spawnExplosion(
      origin,
      color: _selectedSkin.accentColor,
      radius: 160,
      particleCount: 44,
    );

    // Clear all enemy bullets & blast every enemy/asteroid on screen
    for (final child in children.toList()) {
      if (child is EnemyBullet || child is SonicBlastBeam) {
        child.removeFromParent();
      } else if (child is Asteroid) {
        child.destroyFromCollision();
      } else if (child is EnemyShip) {
        child.applyNovaDamage(12);
      }
    }

    _showWaveBanner('NOVA BLAST!');
    _emitHud();
  }

  Vector2 get keyboardMovementVector {
    var dx = 0.0;
    var dy = 0.0;
    if (_pressedKeys.contains(LogicalKeyboardKey.arrowLeft) ||
        _pressedKeys.contains(LogicalKeyboardKey.keyA)) {
      dx -= 1;
    }
    if (_pressedKeys.contains(LogicalKeyboardKey.arrowRight) ||
        _pressedKeys.contains(LogicalKeyboardKey.keyD)) {
      dx += 1;
    }
    if (_pressedKeys.contains(LogicalKeyboardKey.arrowUp) ||
        _pressedKeys.contains(LogicalKeyboardKey.keyW)) {
      dy -= 1;
    }
    if (_pressedKeys.contains(LogicalKeyboardKey.arrowDown) ||
        _pressedKeys.contains(LogicalKeyboardKey.keyS)) {
      dy += 1;
    }
    final vec = Vector2(dx, dy);
    if (vec.length2 > 1) vec.normalize();
    return vec;
  }

  @override
  Color backgroundColor() => const Color(0xFF050714);

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    add(StarfieldComponent());
    _player = PlayerShip();

    final records = await _scoreRepository.loadRecords();
    _highScore = records.highScore;
    _bestWave = records.bestWave;
    _selectedSkin = records.selectedSkin;
    _selectedTerrain = records.selectedTerrain;
    _activeTerrain = _selectedTerrain;
    _emitHud();
  }

  void cycleSkin(int delta) {
    final values = ShipSkin.values;
    final nextIdx = (_selectedSkin.index + delta) % values.length;
    _selectedSkin = values[nextIdx < 0 ? nextIdx + values.length : nextIdx];
    _scoreRepository.savePreferences(skin: _selectedSkin);
    _emitHud();
  }

  void cycleTerrain(int delta) {
    final values = SpaceTerrain.values;
    final nextIdx = (_selectedTerrain.index + delta) % values.length;
    _selectedTerrain = values[nextIdx < 0 ? nextIdx + values.length : nextIdx];
    _activeTerrain = _selectedTerrain;
    _scoreRepository.savePreferences(terrain: _selectedTerrain);
    _emitHud();
  }

  void startGame() {
    _clearBattlefield();
    _score = 0;
    _wave = 1;
    _lives = 3;
    _enemiesDefeated = 0;
    _combo = 0;
    _overdriveCharge = 0.0;
    _nukeCount = 0;
    _isNewHighScore = false;
    _bossActive = false;
    _initialCthulhuSpawned = false;
    _wave1SeraphSpawned = false;
    _goldenShieldDroppedForWave = false;
    _redRotateDroppedForWave = false;
    _heavyLaserBlockIndex = -1;
    _heavyLaserScheduledWave = null;
    _seraphBlockIndex = -1;
    _seraphScheduledWave = null;
    _bossDeck.clear();
    _activeTerrain = _selectedTerrain;
    _waveTimer = 0;
    _enemySpawnTimer = 0.6;
    _asteroidSpawnTimer = 1.6;
    _shakeTimer = 0;
    _pressedKeys.clear();

    if (!_player.isMounted) {
      add(_player);
    }
    _player.resetPosition();

    phase = GamePhase.playing;
    resumeEngine();
    overlays.remove(StartMenuOverlay.id);
    overlays.remove(GameOverOverlay.id);
    overlays.remove(PauseOverlay.id);
    overlays.add(HudOverlay.id);

    _showWaveBanner('WAVE 1');
    _emitHud(clearBoss: true);
  }

  void pauseGame() {
    if (phase != GamePhase.playing) return;
    phase = GamePhase.paused;
    pauseEngine();
    overlays.add(PauseOverlay.id);
  }

  void resumeGame() {
    if (phase != GamePhase.paused) return;
    phase = GamePhase.playing;
    overlays.remove(PauseOverlay.id);
    resumeEngine();
  }

  void returnToMenu() {
    _clearBattlefield();
    if (_player.isMounted) {
      _player.removeFromParent();
    }
    phase = GamePhase.menu;
    resumeEngine();
    overlays.remove(HudOverlay.id);
    overlays.remove(PauseOverlay.id);
    overlays.remove(GameOverOverlay.id);
    overlays.add(StartMenuOverlay.id);
    _emitHud(clearBoss: true, clearWaveBanner: true);
  }

  void _clearBattlefield() {
    for (final child in children.toList()) {
      if (child is EnemyShip ||
          child is Asteroid ||
          child is PlayerBullet ||
          child is NukeMissile ||
          child is EnemyBullet ||
          child is SonicBlastBeam ||
          child is PowerUpPickup ||
          child is ExplosionEffect ||
          child is FloatingScoreText) {
        child.removeFromParent();
      }
    }
  }

  void _showWaveBanner(String text) {
    _waveBannerTimer = 2.0;
    hudNotifier.value = hudNotifier.value.copyWith(waveBannerText: text);
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    super.onDragUpdate(event);
    if (phase == GamePhase.playing && _player.isMounted) {
      _player.moveBy(event.localDelta);
    }
  }

  @override
  KeyEventResult onKeyEvent(
    KeyEvent event,
    Set<LogicalKeyboardKey> keysPressed,
  ) {
    _pressedKeys
      ..clear()
      ..addAll(keysPressed);

    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.space) {
      triggerNovaBlast();
      return KeyEventResult.handled;
    }
    if (event is KeyDownEvent && event.logicalKey == LogicalKeyboardKey.keyN) {
      releaseNuke();
      return KeyEventResult.handled;
    }
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.escape) {
      if (phase == GamePhase.playing) {
        pauseGame();
      } else if (phase == GamePhase.paused) {
        resumeGame();
      }
      return KeyEventResult.handled;
    }
    return KeyEventResult.handled;
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (_shakeTimer > 0) {
      _shakeTimer = max(0, _shakeTimer - dt);
    }

    if (phase != GamePhase.playing) return;

    if (_waveBannerTimer > 0) {
      _waveBannerTimer -= dt;
      if (_waveBannerTimer <= 0) {
        hudNotifier.value = hudNotifier.value.copyWith(clearWaveBanner: true);
      }
    }

    if (!_bossActive) {
      _waveTimer += dt;

      // Spawn weak initial Cthulhu boss early on Wave 1 (unchanged sequence)
      if (_wave == 1 && !_initialCthulhuSpawned && _waveTimer >= 2.5) {
        _initialCthulhuSpawned = true;
        _bossActive = true;
        _showWaveBanner('CTHULHU AWAKENS!');
        add(
          EnemyShip(
            position: Vector2(size.x / 2, -70),
            type: EnemyType.cthulhu,
            wave: 1,
          ),
        );
        _emitHud();
        return;
      }

      // Level 1 Boss: 1-Eye 10-Wings God Monster appears on Wave 1 after Cthulhu
      if (_wave == 1 &&
          _initialCthulhuSpawned &&
          !_wave1SeraphSpawned &&
          _waveTimer >= 5.5) {
        _wave1SeraphSpawned = true;
        _bossActive = true;
        _showWaveBanner('SERAPHIM GOD\nWAVE 1 BOSS');
        add(
          EnemyShip(
            position: Vector2(size.x / 2, -70),
            type: EnemyType.seraphGod,
            wave: 1,
          ),
        );
        _dropGoldenRotateForBoss();
        _emitHud();
        return;
      }

      // Drop Red Rotate once every 5th wave (Wave 5, 10, 15, 20...)
      if (_wave % 5 == 0 && !_redRotateDroppedForWave && _waveTimer >= 3.5) {
        _redRotateDroppedForWave = true;
        add(
          PowerUpPickup(
            position: Vector2(size.x * 0.35, -24),
            type: PowerUpType.redRotate,
          ),
        );
      }

      // Schedule Heavy Laser at most once per 10-wave block (random wave or skipped)
      final currentBlock = (_wave - 1) ~/ 10;
      if (currentBlock != _heavyLaserBlockIndex) {
        _heavyLaserBlockIndex = currentBlock;
        if (_rng.nextDouble() < 0.72) {
          // Pick a non-wave-1 random wave inside this 10-wave block
          final blockStart = currentBlock * 10 + 1;
          final minWave = max(2, blockStart);
          _heavyLaserScheduledWave = minWave + _rng.nextInt(10 - (minWave - blockStart));
        } else {
          _heavyLaserScheduledWave = null;
        }
      }
      if (_heavyLaserScheduledWave == _wave && _waveTimer >= 6.0) {
        _heavyLaserScheduledWave = null;
        add(
          PowerUpPickup(
            position: Vector2(size.x * 0.65, -24),
            type: PowerUpType.heavyLaser,
          ),
        );
      }

      // Drop a Golden Shield opportunity on Waves 9, 19, 29, ...
      if (_wave % 10 == 9 &&
          !_goldenShieldDroppedForWave &&
          _waveTimer >= 4.0) {
        _goldenShieldDroppedForWave = true;
        _showWaveBanner('GOLDEN SHIELD INCOMING!');
        add(
          PowerUpPickup(
            position: Vector2(size.x / 2, -24),
            type: PowerUpType.goldenShield,
          ),
        );
      }

      if (_waveTimer >= _waveDuration) {
        _waveTimer = 0;
        _advanceWave();
      }

      _enemySpawnTimer -= dt;
      if (_enemySpawnTimer <= 0) {
        _spawnEnemy();
        final baseInterval = max(0.45, 1.35 - _wave * 0.08);
        _enemySpawnTimer = baseInterval * (0.8 + _rng.nextDouble() * 0.45);
      }

      _asteroidSpawnTimer -= dt;
      if (_asteroidSpawnTimer <= 0) {
        _spawnAsteroid();
        final beltFactor =
            _activeTerrain == SpaceTerrain.asteroidBelt ? 0.55 : 1.0;
        _asteroidSpawnTimer = max(0.85, (2.5 - _wave * 0.1) * beltFactor) *
            (0.8 + _rng.nextDouble() * 0.5);
      }
    }
  }

  void _advanceWave() {
    _wave++;
    _goldenShieldDroppedForWave = false;
    _redRotateDroppedForWave = false;
    if (_wave > _bestWave) {
      _bestWave = _wave;
    }

    // Schedule Seraphim God once randomly per 20-level block (excluding Wave 1)
    if (_wave >= 2) {
      final seraphBlock = (_wave - 2) ~/ 20;
      if (seraphBlock != _seraphBlockIndex) {
        _seraphBlockIndex = seraphBlock;
        final blockStart = seraphBlock * 20 + 2;
        final candidates = [
          for (var w = blockStart; w < blockStart + 20; w++)
            if (w % 10 != 0) w,
        ];
        _seraphScheduledWave = candidates[_rng.nextInt(candidates.length)];
      }
    }

    if (_wave % 10 == 0) {
      _bossActive = true;
      final tier = EnemyShip.cthulhuTierForWave(_wave);
      _showWaveBanner('CTHULHU TIER $tier\nWAVE $_wave');
      add(
        EnemyShip(
          position: Vector2(size.x / 2, -70),
          type: EnemyType.cthulhu,
          wave: _wave,
        ),
      );
      _dropGoldenRotateForBoss();
    } else if (_seraphScheduledWave == _wave) {
      _seraphScheduledWave = null;
      _bossActive = true;
      _showWaveBanner('SERAPHIM GOD\nAPPEARS!');
      add(
        EnemyShip(
          position: Vector2(size.x / 2, -70),
          type: EnemyType.seraphGod,
          wave: _wave,
        ),
      );
      _dropGoldenRotateForBoss();
    } else if (_wave % 3 == 0) {
      _bossActive = true;
      final variant = _drawShuffledBoss();
      _showWaveBanner('${variant.title}\nBOSS WAVE $_wave');
      add(
        EnemyShip(
          position: Vector2(size.x / 2, -70),
          type: EnemyType.boss,
          wave: _wave,
          bossVariant: variant,
        ),
      );
      _dropGoldenRotateForBoss();
    } else {
      _showWaveBanner('WAVE $_wave');
    }
    _emitHud();
  }

  void _dropGoldenRotateForBoss() {
    if (size.x < 80) return;
    add(
      PowerUpPickup(
        position: Vector2(size.x * 0.5, -28),
        type: PowerUpType.goldenRotate,
      ),
    );
  }

  void _spawnEnemy() {
    if (size.x < 80) return;
    final roll = _rng.nextDouble();
    final EnemyType type;
    if (_wave >= 3 && roll < 0.12) {
      type = EnemyType.sentinel;
    } else if (_wave >= 2 && roll < 0.24) {
      type = EnemyType.bomber;
    } else if (_wave >= 2 && roll < 0.36) {
      type = EnemyType.jellyfish;
    } else if (_wave >= 2 && roll < 0.48) {
      type = EnemyType.heavy;
    } else if (roll < 0.62) {
      type = EnemyType.sniper;
    } else if (roll < 0.74) {
      type = EnemyType.kamikaze;
    } else if (roll < 0.88) {
      type = EnemyType.striker;
    } else {
      type = EnemyType.scout;
    }

    final x = 36 + _rng.nextDouble() * (size.x - 72);
    add(
      EnemyShip(
        position: Vector2(x, -36),
        type: type,
        wave: _wave,
      ),
    );
  }

  void _spawnAsteroid() {
    if (size.x < 80) return;
    final radius = 16.0 + _rng.nextDouble() * 16.0;
    final x = radius + _rng.nextDouble() * (size.x - radius * 2);
    final vx = (_rng.nextDouble() - 0.5) * 55;
    final vy = 105 + _rng.nextDouble() * 75 + _wave * 6;
    final hp = radius > 25 ? 3 : 2;

    add(
      Asteroid(
        position: Vector2(x, -radius - 10),
        radius: radius,
        velocity: Vector2(vx, vy),
        hp: hp,
        scoreValue: radius > 25 ? 90 : 60,
      ),
    );
  }

  void _maybeDropPowerUp(Vector2 pos, {double chance = 0.16}) {
    if (_rng.nextDouble() > chance) return;
    // 14% of random drops are a rare Homing Nuke Missile
    if (_rng.nextDouble() < 0.14) {
      add(PowerUpPickup(position: pos, type: PowerUpType.nuke));
      return;
    }
    const regularDrops = [
      PowerUpType.rapidFire,
      PowerUpType.tripleShot,
      PowerUpType.shield,
      PowerUpType.repair,
    ];
    final type = regularDrops[_rng.nextInt(regularDrops.length)];
    add(PowerUpPickup(position: pos, type: type));
  }

  void onEnemyDestroyed(EnemyShip enemy) {
    _enemiesDefeated++;
    _combo++;
    _overdriveCharge = min(1.0, _overdriveCharge + 0.08);
    final comboMultiplier = 1.0 + min(_combo, 10) * 0.05;
    final points = (enemy.scoreValue * comboMultiplier).round();
    _addScore(points);

    final isBoss = enemy.type == EnemyType.boss ||
        enemy.type == EnemyType.cthulhu ||
        enemy.type == EnemyType.seraphGod;
    spawnExplosion(
      enemy.position.clone(),
      color: enemy.accentColor,
      radius: isBoss ? 68 : enemy.size.x * 0.72,
      particleCount: isBoss ? 42 : 20,
    );
    add(
      FloatingScoreText(
        position: enemy.position.clone(),
        text: '+$points',
        color: isBoss ? const Color(0xFFFFBE0B) : const Color(0xFF00F5D4),
      ),
    );

    if (isBoss) {
      _bossActive = false;
      if (_player.isMounted) {
        _player.clearGoldenRotate();
      }
      triggerShake(intensity: 12, duration: 0.45);
      HapticFeedback.heavyImpact();
      final terrains = SpaceTerrain.values;
      _activeTerrain = terrains[(_activeTerrain.index + 1) % terrains.length];
      _showWaveBanner(
        '${_activeTerrain.system.label}\n${_activeTerrain.label}',
      );
      _maybeDropPowerUp(enemy.position.clone(), chance: 1.0);
      _emitHud(clearBoss: true);
    } else {
      triggerShake(intensity: 3.5, duration: 0.12);
      HapticFeedback.selectionClick();
      _maybeDropPowerUp(
        enemy.position.clone(),
        chance: enemy.type == EnemyType.heavy ? 0.34 : 0.15,
      );
      _emitHud();
    }
  }

  void onAsteroidDestroyed(Vector2 pos, int points, double radius) {
    _addScore(points);
    _overdriveCharge = min(1.0, _overdriveCharge + 0.04);
    spawnExplosion(
      pos,
      color: const Color(0xFF94A3B8),
      radius: radius * 1.1,
      particleCount: 14,
    );
    add(
      FloatingScoreText(
        position: pos,
        text: '+$points',
        color: const Color(0xFFCBD5E1),
      ),
    );
    _maybeDropPowerUp(pos, chance: 0.10);
    _emitHud();
  }

  void onPowerUpCollected(PowerUpType type, Vector2 pos) {
    HapticFeedback.lightImpact();
    add(
      FloatingScoreText(
        position: pos - Vector2(0, 26),
        text: type.label,
        color: type.color,
      ),
    );
    _emitHud();
  }

  void healPlayer() {
    if (_lives < _maxLives) {
      _lives++;
      _emitHud();
    }
  }

  void onShieldBroken(Vector2 pos) {
    triggerShake(intensity: 6, duration: 0.22);
    HapticFeedback.mediumImpact();
    spawnExplosion(
      pos,
      color: const Color(0xFF3A86FF),
      radius: 42,
      particleCount: 22,
    );
  }

  void onPlayerHit(Vector2 pos) {
    _lives = max(0, _lives - 1);
    _combo = 0;
    triggerShake(intensity: 9, duration: 0.3);
    HapticFeedback.mediumImpact();
    spawnExplosion(
      pos,
      color: const Color(0xFFFF4D6D),
      radius: 38,
      particleCount: 26,
    );
    _emitHud();

    if (_lives <= 0) {
      _triggerGameOver();
    }
  }

  Future<void> _triggerGameOver() async {
    phase = GamePhase.gameOver;
    if (_player.isMounted) {
      _player.removeFromParent();
    }
    final records = await _scoreRepository.saveRun(
      score: _score,
      wave: _wave,
    );
    _highScore = records.highScore;
    _bestWave = records.bestWave;
    _emitHud(clearBoss: true, clearWaveBanner: true);

    overlays.remove(HudOverlay.id);
    overlays.remove(PauseOverlay.id);
    overlays.add(GameOverOverlay.id);
  }

  void _addScore(int points) {
    _score += points;
    if (_score > _highScore) {
      _highScore = _score;
      _isNewHighScore = true;
    }
  }

  void updateBossHealth(double fraction, [String? name]) {
    hudNotifier.value = hudNotifier.value.copyWith(
      bossHealthFraction: fraction,
      bossName: name,
    );
  }

  void syncPowerUpState() {
    if (!_player.isMounted) return;
    hudNotifier.value = hudNotifier.value.copyWith(
      hasShield: _player.hasShield,
      goldenShieldHp: _player.goldenShieldHp,
      goldenShieldMaxHp: _player.goldenShieldMaxHp,
      rapidFireRemaining: _player.rapidFireRemaining,
      tripleShotRemaining: _player.tripleShotRemaining,
      redRotateRemaining: _player.redRotateRemaining,
      hasGoldenRotate: _player.hasGoldenRotate,
    );
  }

  void spawnExplosion(
    Vector2 pos, {
    required Color color,
    double radius = 28,
    int particleCount = 18,
  }) {
    add(
      ExplosionEffect(
        position: pos,
        color: color,
        radius: radius,
        particleCount: particleCount,
      ),
    );
  }

  void triggerShake({double intensity = 6, double duration = 0.2}) {
    _shakeIntensity = max(_shakeIntensity, intensity);
    _shakeTimer = max(_shakeTimer, duration);
  }

  void _emitHud({bool clearBoss = false, bool clearWaveBanner = false}) {
    hudNotifier.value = hudNotifier.value.copyWith(
      score: _score,
      highScore: _highScore,
      bestWave: _bestWave,
      wave: _wave,
      lives: _lives,
      maxLives: _maxLives,
      enemiesDefeated: _enemiesDefeated,
      combo: _combo,
      overdriveCharge: _overdriveCharge,
      nukeCount: _nukeCount,
      isNewHighScore: _isNewHighScore,
      selectedSkin: _selectedSkin,
      selectedTerrain: _activeTerrain,
      hasShield: _player.isMounted && _player.hasShield,
      goldenShieldHp: _player.isMounted ? _player.goldenShieldHp : 0,
      goldenShieldMaxHp: _player.isMounted ? _player.goldenShieldMaxHp : 0,
      rapidFireRemaining: _player.isMounted ? _player.rapidFireRemaining : 0,
      tripleShotRemaining: _player.isMounted ? _player.tripleShotRemaining : 0,
      redRotateRemaining: _player.isMounted ? _player.redRotateRemaining : 0,
      hasGoldenRotate: _player.isMounted && _player.hasGoldenRotate,
      clearBoss: clearBoss,
      clearWaveBanner: clearWaveBanner,
    );
  }

  @override
  void render(Canvas canvas) {
    if (_shakeTimer > 0) {
      final dx = (_rng.nextDouble() * 2 - 1) * _shakeIntensity;
      final dy = (_rng.nextDouble() * 2 - 1) * _shakeIntensity;
      canvas.save();
      canvas.translate(dx, dy);
      super.render(canvas);
      canvas.restore();
    } else {
      super.render(canvas);
    }
  }
}
