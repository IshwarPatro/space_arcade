import 'dart:math';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../../models/game_state.dart';
import '../pixel_art.dart';
import '../space_arcade_game.dart';
import 'asteroid.dart';
import 'bullet.dart';
import 'enemy_ship.dart';
import 'power_up.dart';

class PlayerShip extends PositionComponent
    with HasGameReference<SpaceArcadeGame>, CollisionCallbacks {
  PlayerShip()
      : super(
          size: Vector2(52, 56),
          anchor: Anchor.center,
        );

  double _fireCooldown = 0;
  double _invulnerableTimer = 0;
  double _thrusterPhase = 0;
  double _tilt = 0;
  double _rapidFireTimer = 0;
  double _tripleShotTimer = 0;
  double _redRotateTimer = 0;
  bool _hasGoldenRotate = false;
  double _rotateLaserAngle = 0;
  double _rotateTickCooldown = 0;
  bool _hasShield = false;
  int _goldenShieldHp = 0;
  int _goldenShieldMaxHp = 0;

  bool get hasShield => _hasShield;
  bool get hasGoldenShield => _goldenShieldHp > 0 && _goldenShieldMaxHp > 0;
  int get goldenShieldHp => _goldenShieldHp;
  int get goldenShieldMaxHp => _goldenShieldMaxHp;
  double get rapidFireRemaining => _rapidFireTimer;
  double get tripleShotRemaining => _tripleShotTimer;
  double get redRotateRemaining => _redRotateTimer;
  bool get hasGoldenRotate => _hasGoldenRotate;
  bool get isInvulnerable => _invulnerableTimer > 0;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    add(
      PolygonHitbox.relative(
        [
          Vector2(0.0, -0.88),
          Vector2(0.82, 0.52),
          Vector2(0.35, 0.85),
          Vector2(-0.35, 0.85),
          Vector2(-0.82, 0.52),
        ],
        parentSize: size,
      ),
    );
  }

  void resetPosition() {
    final w = game.size.x > 0 ? game.size.x : 400.0;
    final h = game.size.y > 0 ? game.size.y : 800.0;
    position.setValues(w / 2, h - 110);
    _fireCooldown = 0;
    _invulnerableTimer = 1.2;
    _rapidFireTimer = 0;
    _tripleShotTimer = 0;
    _redRotateTimer = 0;
    _hasGoldenRotate = false;
    _rotateLaserAngle = 0;
    _rotateTickCooldown = 0;
    _hasShield = false;
    _goldenShieldHp = 0;
    _goldenShieldMaxHp = 0;
    _tilt = 0;
  }

  void moveBy(Vector2 delta) {
    if (game.phase != GamePhase.playing) return;
    position.add(delta);
    _clampToBounds();
    _tilt = (delta.x * 0.03).clamp(-0.24, 0.24);
  }

  void _clampToBounds() {
    final w = game.size.x;
    final h = game.size.y;
    if (w <= 0 || h <= 0) return;
    position.x = position.x.clamp(28.0, w - 28.0);
    position.y = position.y.clamp(h * 0.22, h - 46.0);
  }

  /// Clears active attack power-ups so attack styles never stack.
  /// Shields (regular & golden) are explicitly preserved.
  void _clearAttackPowerUps() {
    _rapidFireTimer = 0;
    _tripleShotTimer = 0;
    _redRotateTimer = 0;
    _hasGoldenRotate = false;
  }

  void clearGoldenRotate() {
    if (!_hasGoldenRotate) return;
    _hasGoldenRotate = false;
    game.syncPowerUpState();
  }

  void applyPowerUp(PowerUpType type) {
    switch (type) {
      case PowerUpType.rapidFire:
        _clearAttackPowerUps();
        _rapidFireTimer = 8.5;
      case PowerUpType.tripleShot:
        _clearAttackPowerUps();
        _tripleShotTimer = 9.0;
      case PowerUpType.redRotate:
        _clearAttackPowerUps();
        _redRotateTimer = 5.0;
      case PowerUpType.goldenRotate:
        _clearAttackPowerUps();
        _hasGoldenRotate = true;
      case PowerUpType.heavyLaser:
        _clearAttackPowerUps();
        game.triggerHeavyLaserWaveClear();
      case PowerUpType.nuke:
        game.addNukeCharge();
      case PowerUpType.shield:
        _hasShield = true;
      case PowerUpType.goldenShield:
        final durability = game.goldenShieldDurabilityForUpcomingCthulhu();
        _goldenShieldMaxHp = durability;
        _goldenShieldHp = durability;
      case PowerUpType.repair:
        game.healPlayer();
    }
    game.syncPowerUpState();
  }

  void expireGoldenShield() {
    if (!hasGoldenShield) return;
    _goldenShieldHp = 0;
    _goldenShieldMaxHp = 0;
    game.onGoldenShieldBroken(position.clone(), expiredByBossThreshold: true);
    game.syncPowerUpState();
  }

  @override
  void update(double dt) {
    super.update(dt);
    _thrusterPhase += dt * 16;
    _tilt *= pow(0.001, dt).toDouble();

    if (game.phase != GamePhase.playing) return;

    final kbVelocity = game.keyboardMovementVector;
    if (kbVelocity.length2 > 0) {
      final step = kbVelocity * 340 * dt;
      position.add(step);
      _clampToBounds();
      _tilt = (kbVelocity.x * 0.2).clamp(-0.24, 0.24);
    }

    if (_invulnerableTimer > 0) {
      _invulnerableTimer = max(0, _invulnerableTimer - dt);
    }

    var powerUpChanged = false;
    if (_rapidFireTimer > 0) {
      _rapidFireTimer = max(0, _rapidFireTimer - dt);
      powerUpChanged = true;
    }
    if (_tripleShotTimer > 0) {
      _tripleShotTimer = max(0, _tripleShotTimer - dt);
      powerUpChanged = true;
    }
    if (_redRotateTimer > 0) {
      _redRotateTimer = max(0, _redRotateTimer - dt);
      powerUpChanged = true;
    }
    if (powerUpChanged) {
      game.syncPowerUpState();
    }

    // Rotating laser beams (Red Rotate damages all; Golden Rotate only counters enemy attacks)
    if (_redRotateTimer > 0 || _hasGoldenRotate) {
      _rotateLaserAngle += dt * 4.8;
      _rotateTickCooldown -= dt;
      if (_rotateTickCooldown <= 0) {
        _rotateTickCooldown = 0.08;
        if (_redRotateTimer > 0) {
          game.applyRedRotateSweep(position, 138.0);
        } else if (_hasGoldenRotate) {
          game.applyGoldenRotateCounter(position, 128.0);
        }
      }
    }

    _fireCooldown -= dt;
    if (_fireCooldown <= 0) {
      if (game.selectedSkin == ShipSkin.cyberHornet) {
        final halfW = _tripleShotTimer > 0 ? 20.0 : 9.0;
        game.applyLaserBeamDamage(
          centerX: position.x,
          halfWidth: halfW,
          maxY: position.y - size.y * 0.45,
          damage: 1,
        );
        _fireCooldown = _rapidFireTimer > 0 ? 0.055 : 0.095;
      } else {
        _fire();
        final baseInterval = switch (game.selectedSkin) {
          ShipSkin.vanguard => 0.20,
          ShipSkin.crimsonViper => 0.155,
          ShipSkin.neonPhantom => 0.23,
          ShipSkin.goldMaharaja => 0.28,
          ShipSkin.cyberHornet => 0.095,
        };
        _fireCooldown =
            _rapidFireTimer > 0 ? baseInterval * 0.55 : baseInterval;
      }
    }
  }

  void _fire() {
    final nose = Vector2(position.x, position.y - size.y * 0.52);
    final bulletColor = _rapidFireTimer > 0
        ? const Color(0xFFFFBE0B)
        : game.selectedSkin.accentColor;

    switch (game.selectedSkin) {
      case ShipSkin.vanguard:
        if (_tripleShotTimer > 0) {
          _spawnSpread(nose, [-0.20, 0.0, 0.20], 660, bulletColor);
        } else {
          game.add(PlayerBullet(position: nose, color: bulletColor));
        }

      case ShipSkin.crimsonViper:
        // Twin rapid wingtip cannons
        if (_tripleShotTimer > 0) {
          _spawnSpread(nose, [-0.24, -0.08, 0.08, 0.24], 680, bulletColor);
        } else {
          for (final dx in [-14.0, 14.0]) {
            game.add(
              PlayerBullet(
                position: nose + Vector2(dx, 8),
                velocity: Vector2(0, -690),
                color: bulletColor,
              ),
            );
          }
        }

      case ShipSkin.neonPhantom:
        // Spread plasma fan
        final angles = _tripleShotTimer > 0
            ? [-0.34, -0.17, 0.0, 0.17, 0.34]
            : [-0.16, 0.0, 0.16];
        _spawnSpread(nose, angles, 640, bulletColor);

      case ShipSkin.goldMaharaja:
        // Heavy 2x damage rail cannon
        if (_tripleShotTimer > 0) {
          for (final spreadAngle in [-0.18, 0.0, 0.18]) {
            game.add(
              PlayerBullet(
                position: nose + Vector2(spreadAngle * 30, 0),
                velocity: Vector2(
                  sin(spreadAngle) * 620,
                  -cos(spreadAngle) * 620,
                ),
                damage: 2,
                color: bulletColor,
                size: Vector2(9, 20),
              ),
            );
          }
        } else {
          game.add(
            PlayerBullet(
              position: nose,
              velocity: Vector2(0, -640),
              damage: 2,
              color: bulletColor,
              size: Vector2(10, 22),
            ),
          );
        }

      case ShipSkin.cyberHornet:
        // Handled by continuous green laser beam in update() & render()
        break;
    }
  }

  void _spawnSpread(
    Vector2 origin,
    List<double> angles,
    double speed,
    Color color,
  ) {
    for (final spreadAngle in angles) {
      game.add(
        PlayerBullet(
          position: origin + Vector2(spreadAngle * 28, 0),
          velocity: Vector2(sin(spreadAngle) * speed, -cos(spreadAngle) * speed),
          color: color,
        ),
      );
    }
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);
    if (game.phase != GamePhase.playing) return;

    if (other is PowerUpPickup) {
      final type = other.type;
      other.removeFromParent();
      applyPowerUp(type);
      game.onPowerUpCollected(type, position.clone());
      return;
    }

    if (other is EnemyBullet) {
      other.removeFromParent();
      _takeHit(damage: other.isMine ? 10 : 6);
      return;
    }

    if (other is Asteroid) {
      other.destroyFromCollision();
      _takeHit(damage: 10);
      return;
    }

    if (other is EnemyShip) {
      final isBossLike = other.type == EnemyType.boss ||
          other.type == EnemyType.cthulhu ||
          other.type == EnemyType.seraphGod;
      if (!isBossLike) {
        other.destroyFromCollision();
      }
      _takeHit(damage: isBossLike ? 14 : 10);
    }
  }

  void hitBySonicBlast() {
    _takeHit(damage: 12);
  }

  void _takeHit({int damage = 8}) {
    if (_invulnerableTimer > 0) return;

    if (hasGoldenShield) {
      _goldenShieldHp = max(0, _goldenShieldHp - damage);
      _invulnerableTimer = 0.45;
      if (_goldenShieldHp <= 0) {
        _goldenShieldMaxHp = 0;
        game.onGoldenShieldBroken(position.clone());
      } else {
        game.triggerShake(intensity: 3.5, duration: 0.12);
      }
      game.syncPowerUpState();
      return;
    }

    if (_hasShield) {
      _hasShield = false;
      _invulnerableTimer = 0.9;
      game.onShieldBroken(position.clone());
      game.syncPowerUpState();
      return;
    }

    _invulnerableTimer = 1.65;
    game.onPlayerHit(position.clone());
  }

  @override
  void render(Canvas canvas) {
    if (_invulnerableTimer > 0 && ((_invulnerableTimer * 16).floor().isEven)) {
      return;
    }

    // Continuous green laser beam for Cyber Hornet
    if (game.phase == GamePhase.playing &&
        game.selectedSkin == ShipSkin.cyberHornet) {
      final beamLength = position.y + 40;
      final pulse = sin(_thrusterPhase * 1.4) * 1.5;
      final outerW = (_tripleShotTimer > 0 ? 22.0 : 10.0) + pulse;
      final coreW = (_tripleShotTimer > 0 ? 10.0 : 4.0);
      final beamColor = _rapidFireTimer > 0
          ? const Color(0xFF00F5D4)
          : const Color(0xFF39FF14);

      // Outer green pixel beam
      canvas.drawRect(
        Rect.fromLTWH(
          size.x / 2 - outerW / 2,
          -beamLength,
          outerW,
          beamLength + 4,
        ),
        Paint()
          ..color = beamColor.withValues(alpha: 0.42)
          ..isAntiAlias = false,
      );
      // Mid bright green beam
      canvas.drawRect(
        Rect.fromLTWH(
          size.x / 2 - (outerW * 0.62) / 2,
          -beamLength,
          outerW * 0.62,
          beamLength + 4,
        ),
        Paint()
          ..color = beamColor
          ..isAntiAlias = false,
      );
      // White-hot pixel core
      canvas.drawRect(
        Rect.fromLTWH(
          size.x / 2 - coreW / 2,
          -beamLength,
          coreW,
          beamLength + 4,
        ),
        Paint()
          ..color = Colors.white
          ..isAntiAlias = false,
      );
    }

    // Rotating laser cross beams (Red Rotate / Golden Rotate)
    if (game.phase == GamePhase.playing &&
        (_redRotateTimer > 0 || _hasGoldenRotate)) {
      final isGold = _hasGoldenRotate && _redRotateTimer <= 0;
      final beamColor =
          isGold ? const Color(0xFFFFD700) : const Color(0xFFFF1744);
      final radius = isGold ? 128.0 : 138.0;

      canvas.save();
      canvas.translate(size.x / 2, size.y / 2);
      canvas.rotate(_rotateLaserAngle);

      final outerPaint = Paint()
        ..color = beamColor.withValues(alpha: 0.45)
        ..isAntiAlias = false;
      final mainPaint = Paint()
        ..color = beamColor
        ..isAntiAlias = false;
      final corePaint = Paint()
        ..color = Colors.white
        ..isAntiAlias = false;

      // Cross rotating pixel laser arms
      for (final rot in [0.0, pi / 2]) {
        canvas.save();
        canvas.rotate(rot);
        canvas.drawRect(
          Rect.fromLTWH(-radius, -6, radius * 2, 12),
          outerPaint,
        );
        canvas.drawRect(
          Rect.fromLTWH(-radius, -3.5, radius * 2, 7),
          mainPaint,
        );
        canvas.drawRect(
          Rect.fromLTWH(-radius, -1.5, radius * 2, 3),
          corePaint,
        );
        canvas.restore();
      }
      canvas.restore();
    }

    canvas.save();
    canvas.translate(size.x / 2, size.y / 2);
    canvas.rotate(_tilt);

    // 2-frame retro pixel thruster flame
    final flameFrame = _thrusterPhase.floor().isEven
        ? PixelSprites.thrusterA
        : PixelSprites.thrusterB;
    drawPixelSprite(
      canvas,
      rows: flameFrame,
      palette: PixelSprites.thrusterPalette,
      pixelSize: 4,
      center: const Offset(0, 32),
    );

    // Main 13x14 pixel starfighter (active skin)
    drawPixelSprite(
      canvas,
      rows: PixelSprites.rowsForSkin(game.selectedSkin),
      palette: PixelSprites.paletteForSkin(game.selectedSkin),
      pixelSize: 4,
    );

    // Stepped pixel energy shield frame (Golden Shield takes visual priority)
    if (hasGoldenShield || _hasShield) {
      final shieldColor = hasGoldenShield
          ? const Color(0xFFFFD700)
          : const Color(0xFF3A86FF);
      final fill = Paint()
        ..color = shieldColor.withValues(alpha: hasGoldenShield ? 0.20 : 0.14)
        ..isAntiAlias = false;
      final stroke = Paint()
        ..color = shieldColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = hasGoldenShield ? 3.5 : 3.0
        ..isAntiAlias = false;

      final s = hasGoldenShield ? 37.0 : 34.0;
      const cut = 10.0;
      final oct = Path()
        ..moveTo(-s + cut, -s)
        ..lineTo(s - cut, -s)
        ..lineTo(s, -s + cut)
        ..lineTo(s, s - cut)
        ..lineTo(s - cut, s)
        ..lineTo(-s + cut, s)
        ..lineTo(-s, s - cut)
        ..lineTo(-s, -s + cut)
        ..close();
      canvas.drawPath(oct, fill);
      canvas.drawPath(oct, stroke);
    }

    canvas.restore();
  }
}
