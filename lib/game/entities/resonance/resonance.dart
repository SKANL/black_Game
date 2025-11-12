import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flutter/painting.dart';
import 'package:game_black/game/entities/level/collision_resolver.dart';
import 'package:game_black/game/entities/level/wall.dart';
import 'package:game_black/game/entities/resonance/resonance_ai.dart';

/// Estados posibles de una Resonancia
enum ResonanceState {
  /// Movimiento aleatorio, sin objetivo
  erratic,

  /// Persiguiendo al jugador después de detectar un Ping
  hunting,

  /// Muriendo o muerta
  dead,
}

/// Representa una Resonancia - Sujeto fallido del Proyecto Casandra
///
/// Las Resonancias son los "hermanos fallidos" del jugador. Son sujetos
/// que no pudieron soportar la Imbuición sónica y se convirtieron en
/// criaturas que sufren de sobrecarga sensorial constante.
///
/// Comportamiento:
/// - **ERRÁTICO**: Movimiento lento aleatorio, sin objetivo
/// - **CAZANDO**: Detecta Ping del jugador y persigue su última posición
/// - **MUERTO**: Ha sido derrotado, deja caer un Núcleo Resonante
class Resonance extends PositionComponent with HasGameReference {
  Resonance({
    required Vector2 position,
    required this.levelWalls,
  }) : super(
          position: position,
          size: Vector2.all(resonanceRadius * 2),
          anchor: Anchor.center,
        ) {
    ai = ResonanceAI(resonance: this);
  }

  /// Radio visual de la Resonancia
  static const resonanceRadius = 5.0;

  /// Velocidad máxima en estado ERRÁTICO
  static const erraticSpeed = 60.0;

  /// Velocidad máxima en estado CAZANDO
  static const huntingSpeed = 120.0;

  /// Distancia a la que detecta al jugador en estado CAZANDO
  static const detectionRange = 250.0;

  /// Tiempo que mantiene estado CAZANDO sin detectar jugador
  static const huntingTimeout = 3.0;

  /// Vida máxima
  static const maxHealth = 100.0;

  // Estado actual
  ResonanceState state = ResonanceState.erratic;

  // Vida actual
  double health = maxHealth;

  // Velocidad actual
  late Vector2 velocity = Vector2.zero();

  // Dirección objetivo (para movimiento errático)
  late Vector2 targetDirection = _randomDirection();

  // Última posición conocida del jugador
  Vector2? lastKnownPlayerPosition;

  // Timer para cambios de dirección en estado errático
  double directionChangeTimer = 0;
  static const directionChangeInterval = 2.0;

  // Timer para timeout de caza
  double huntingTimer = 0;

  // Referencia a paredes del nivel para colisiones
  late List<Wall> levelWalls;

  // Sistema de IA
  late ResonanceAI ai;

  // Callbacks para eventos de audio
  void Function()? onStateChangedToHunting;
  void Function()? onDeath;

  // Revelación temporal (cuando es afectada por Ping/Shockwave)
  bool _isRevealed = false;
  double _revealTimer = 0;

  // Timer para efecto de muerte
  double _deathTimer = 0;
  static const deathDuration = 0.5;

  @override
  void update(double dt) {
    super.update(dt);

    // Si está muerta, solo animar muerte
    if (state == ResonanceState.dead) {
      _deathTimer += dt;
      if (_deathTimer >= deathDuration) {
        removeFromParent();
      }
      return;
    }

    // Actualizar temporizador de revelación
    if (_revealTimer > 0) {
      _revealTimer -= dt;
      if (_revealTimer <= 0) {
        _isRevealed = false;
      }
    }

    // Actualizar IA
    ai.update(dt);

    // Aplicar velocidad a posición
    final newPosition = position + velocity * dt;

    // Resolver colisiones con paredes
    final resolvedPosition = _resolveCollisions(newPosition);
    position = resolvedPosition;
  }

  /// Resuelve colisiones contra paredes del nivel
  Vector2 _resolveCollisions(Vector2 newPosition) {
    var currentPosition = newPosition;

    for (final wall in levelWalls) {
      if (CollisionResolver.checkCircleWallCollision(
        currentPosition,
        resonanceRadius,
        wall,
      )) {
        currentPosition = CollisionResolver.resolveCircleWallCollision(
          currentPosition,
          resonanceRadius,
          wall,
        );

        // En colisión con pared, cambiar dirección si está errático
        if (state == ResonanceState.erratic) {
          targetDirection = _randomDirection();
        }
      }
    }

    return currentPosition;
  }

  /// Genera una dirección aleatoria normalizada
  Vector2 _randomDirection() {
    final random = math.Random();
    final angle = random.nextDouble() * math.pi * 2;
    return Vector2(math.cos(angle), math.sin(angle));
  }

  /// Recibe daño de un ataque
  void takeDamage(double damage) {
    if (state == ResonanceState.dead) return;

    health -= damage;
    _isRevealed = true;
    _revealTimer = 0.3;

    if (health <= 0) {
      health = 0;
      state = ResonanceState.dead;
      velocity = Vector2.zero();
      _deathTimer = 0;
      
      // Notificar muerte para audio
      onDeath?.call();
    }
  }

  /// Notifica que ha detectado un Ping
  /// [pingPosition] es el origen del Ping
  void onPingDetected(Vector2 pingPosition) {
    if (state == ResonanceState.dead) return;

    final wasErratic = state == ResonanceState.erratic;
    state = ResonanceState.hunting;
    lastKnownPlayerPosition = pingPosition.clone();
    huntingTimer = 0;
    _isRevealed = true;
    _revealTimer = 1.5;
    
    // Notificar cambio a hunting para audio (solo si era errático)
    if (wasErratic) {
      onStateChangedToHunting?.call();
    }
  }

  /// Notifica que ha visto al jugador directamente
  void onPlayerSighted(Vector2 playerPosition) {
    if (state == ResonanceState.dead) return;

    state = ResonanceState.hunting;
    lastKnownPlayerPosition = playerPosition.clone();
    huntingTimer = 0;
  }

  /// Revela temporalmente la Resonancia
  void revealTemporarily(double duration) {
    _isRevealed = true;
    _revealTimer = duration;
  }

  /// Verifica si está muerta
  bool get isDead => state == ResonanceState.dead;

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    // Solo renderizar si está revelada o está cazando (visible por agonía)
    if (!_isRevealed && state != ResonanceState.hunting) {
      return;
    }

    // Cálculo de opacidad basado en estado
    double opacity = 1.0;
    if (state == ResonanceState.dead) {
      // Fade out durante muerte
      opacity = 1.0 - (_deathTimer / deathDuration);
    } else if (!_isRevealed) {
      // Ligeramente visible en estado hunting
      opacity = 0.3;
    }

    // Color base: Rojo oscuro (representa corrupción sónica)
    final baseColor = state == ResonanceState.dead
        ? const Color.fromARGB(255, 60, 0, 0) // Más oscuro al morir
        : const Color.fromARGB(255, 128, 0, 0); // Rojo sangre

    // Cuerpo principal (círculo rojo oscuro)
    final bodyPaint = Paint()
      ..color = baseColor.withOpacity(opacity)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset.zero, resonanceRadius, bodyPaint);

    // Aura distorsionada (más agresiva que la del jugador)
    if (state != ResonanceState.dead) {
      final auraPaint = Paint()
        ..color = Color.fromARGB(
          (100 * opacity).toInt(),
          200,
          0,
          0,
        ) // Rojo brillante
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;

      // Aura pulsante (más rápida si está cazando)
      final pulseSpeed = state == ResonanceState.hunting ? 3.0 : 1.5;
      final pulseRadius = resonanceRadius +
          2 +
          math.sin(game.currentTime() * pulseSpeed) * 2;

      canvas.drawCircle(Offset.zero, pulseRadius, auraPaint);
    }

    // Indicador de dirección si está cazando
    if (state == ResonanceState.hunting && velocity.length > 10) {
      final directionPaint = Paint()
        ..color = Color.fromARGB(
          (150 * opacity).toInt(),
          255,
          50,
          50,
        )
        ..strokeWidth = 1.5;

      final direction = velocity.normalized();
      final directionEnd = direction * (resonanceRadius + 3);
      canvas.drawLine(Offset.zero, directionEnd.toOffset(), directionPaint);
    }

    // Barra de vida (solo visible si está dañada y revelada)
    if (_isRevealed && health < maxHealth && state != ResonanceState.dead) {
      _renderHealthBar(canvas, opacity);
    }
  }

  /// Renderiza barra de vida sobre la Resonancia
  void _renderHealthBar(Canvas canvas, double opacity) {
    const barWidth = 20.0;
    const barHeight = 3.0;
    const barOffsetY = -resonanceRadius - 8;

    // Fondo de la barra (rojo oscuro)
    final bgPaint = Paint()
      ..color = Color.fromARGB(
        (100 * opacity).toInt(),
        80,
        0,
        0,
      )
      ..style = PaintingStyle.fill;

    canvas.drawRect(
      Rect.fromLTWH(-barWidth / 2, barOffsetY, barWidth, barHeight),
      bgPaint,
    );

    // Barra de vida actual (rojo brillante)
    final healthPaint = Paint()
      ..color = Color.fromARGB(
        (200 * opacity).toInt(),
        255,
        0,
        0,
      )
      ..style = PaintingStyle.fill;

    final healthWidth = (health / maxHealth) * barWidth;
    canvas.drawRect(
      Rect.fromLTWH(-barWidth / 2, barOffsetY, healthWidth, barHeight),
      healthPaint,
    );
  }
}
