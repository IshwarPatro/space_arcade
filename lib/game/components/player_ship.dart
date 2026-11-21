import 'dart:math';

import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

import '../../models/game_state.dart';
import '../space_arcade_game.dart';
import 'asteroid.dart';
import 'bullet.dart';
import 'enemy_ship.dart';
import 'power_up.dart';

class PlayerShip extends PositionComponent
    with HasGameReference<SpaceArcadeGame>, CollisionCallbacks {
  PlayerShip()
      : super(
          size: Vector2(48, 56),
          anchor: Anchor.center,
        );

  double _fireCooldown = 0;
  double _invulnerableTimer = 0;
  double _thrusterPhase = 0;
  double _tilt = 0;
  double _rapidFireTimer = 0;
  double _tripleShotTimer = 0;
  bool _hasShield = false;

  bool get hasShield => _hasShield;
  double get rapidFireRemaining => _rapidFireTimer;
  double get tripleShotRemaining => _tripleShotTimer;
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
    _hasShield = false;
    _tilt = 0;
  }

  void moveBy(Vector2 delta) {
    if (game.phase != GamePhase.playing) return;
    position.add(delta);
    _clampToBounds();
    _tilt = (delta.x * 0.035).clamp(-0.32, 0.32);
  }

  void _clampToBounds() {
    final w = game.size.x;
    final h = game.size.y;
    if (w <= 0 || h <= 0) return;
    position.x = position.x.clamp(28.0, w - 28.0);
    position.y = position.y.clamp(h * 0.22, h - 46.0);
  }

  void applyPowerUp(PowerUpType type) {
    switch (type) {
      case PowerUpType.rapidFire:
        _rapidFireTimer = 8.5;
      case PowerUpType.tripleShot:
        _tripleShotTimer = 9.0;
      case PowerUpType.shield:
        _hasShield = true;
      case PowerUpType.repair:
        game.healPlayer();
    }
    game.syncPowerUpState();
  }

  @override
  void update(double dt) {
    super.update(dt);
    _thrusterPhase += dt * 24;
    _tilt *= pow(0.001, dt).toDouble();

    if (game.phase != GamePhase.playing) return;

    // Keyboard movement support
    final kbVelocity = game.keyboardMovementVector;
    if (kbVelocity.length2 > 0) {
      final step = kbVelocity * 340 * dt;
      position.add(step);
      _clampToBounds();
      _tilt = (kbVelocity.x * 0.24).clamp(-0.3, 0.3);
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
    if (powerUpChanged) {
      game.syncPowerUpState();
    }

    // Auto-fire
    _fireCooldown -= dt;
    if (_fireCooldown <= 0) {
      _fire();
      _fireCooldown = _rapidFireTimer > 0 ? 0.105 : 0.21;
    }
  }

  void _fire() {
    final nose = Vector2(position.x, position.y - size.y * 0.52);
    final bulletColor = _rapidFireTimer > 0
        ? const Color(0xFFFFB703)
        : const Color(0xFF00F5D4);

    if (_tripleShotTimer > 0) {
      const speed = 660.0;
      for (final spreadAngle in [-0.20, 0.0, 0.20]) {
        final vx = sin(spreadAngle) * speed;
        final vy = -cos(spreadAngle) * speed;
        game.add(
          PlayerBullet(
            position: nose + Vector2(spreadAngle * 28, 0),
            velocity: Vector2(vx, vy),
            color: bulletColor,
          ),
        );
      }
    } else {
      game.add(
        PlayerBullet(
          position: nose,
          color: bulletColor,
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
      _takeHit();
      return;
    }

    if (other is Asteroid) {
      other.destroyFromCollision();
      _takeHit();
      return;
    }

    if (other is EnemyShip) {
      if (other.type != EnemyType.boss) {
        other.destroyFromCollision();
      }
      _takeHit();
    }
  }

  void _takeHit() {
    if (_invulnerableTimer > 0) return;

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
    // Blink when invulnerable
    if (_invulnerableTimer > 0 && ((_invulnerableTimer * 16).floor().isEven)) {
      return;
    }

    canvas.save();
    canvas.translate(size.x / 2, size.y / 2);
    canvas.rotate(_tilt);

    final halfW = size.x / 2;
    final halfH = size.y / 2;

    // Thruster flame
    final flameLen = 11.0 + sin(_thrusterPhase) * 4.5;
    final flamePath = Path()
      ..moveTo(-7, halfH - 5)
      ..lineTo(0, halfH + flameLen)
      ..lineTo(7, halfH - 5)
      ..close();
    canvas.drawPath(
      flamePath,
      Paint()
        ..color = const Color(0xFFFF6B35).withValues(alpha: 0.9)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
    final innerFlame = Path()
      ..moveTo(-3.5, halfH - 5)
      ..lineTo(0, halfH + flameLen * 0.65)
      ..lineTo(3.5, halfH - 5)
      ..close();
    canvas.drawPath(innerFlame, Paint()..color = const Color(0xFFFFF3B0));

    // Wings
    final wingPath = Path()
      ..moveTo(0, -halfH + 8)
      ..lineTo(halfW, halfH - 10)
      ..lineTo(halfW - 7, halfH - 3)
      ..lineTo(7, halfH - 9)
      ..lineTo(-7, halfH - 9)
      ..lineTo(-halfW + 7, halfH - 3)
      ..lineTo(-halfW, halfH - 10)
      ..close();
    canvas.drawPath(wingPath, Paint()..color = const Color(0xFF1D4ED8));
    canvas.drawPath(
      wingPath,
      Paint()
        ..color = const Color(0xFF38BDF8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    // Main fuselage
    final bodyPath = Path()
      ..moveTo(0, -halfH)
      ..lineTo(10, -2)
      ..lineTo(8, halfH - 4)
      ..lineTo(-8, halfH - 4)
      ..lineTo(-10, -2)
      ..close();
    canvas.drawPath(bodyPath, Paint()..color = const Color(0xFFE2E8F0));

    // Cockpit canopy
    final canopyRect = Rect.fromCenter(
      center: const Offset(0, -6),
      width: 9,
      height: 17,
    );
    canvas.drawOval(canopyRect, Paint()..color = const Color(0xFF00F5D4));
    canvas.drawOval(
      canopyRect.deflate(2),
      Paint()..color = Colors.white.withValues(alpha: 0.55),
    );

    // Wingtip cannons
    final cannonPaint = Paint()..color = const Color(0xFF00F5D4);
    canvas.drawRect(Rect.fromLTWH(-halfW + 3, 4, 3, 10), cannonPaint);
    canvas.drawRect(Rect.fromLTWH(halfW - 6, 4, 3, 10), cannonPaint);

    // Energy shield ring
    if (_hasShield) {
      final shieldRadius = max(halfW, halfH) + 8;
      canvas.drawCircle(
        Offset.zero,
        shieldRadius,
        Paint()
          ..color = const Color(0xFF3A86FF).withValues(alpha: 0.16),
      );
      canvas.drawCircle(
        Offset.zero,
        shieldRadius,
        Paint()
          ..color = const Color(0xFF3A86FF).withValues(alpha: 0.85)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4,
      );
    }

    canvas.restore();
  }
}
