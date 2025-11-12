import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:game_black/game/entities/resonance/resonance.dart';

/// Sistema de IA para las Resonancias
///
/// Gestiona el comportamiento de las Resonancias según su estado:
/// - **ERRÁTICO**: Movimiento aleatorio lento
/// - **CAZANDO**: Persecución activa del jugador
/// - **MUERTO**: Sin comportamiento
class ResonanceAI {
  ResonanceAI({required this.resonance});

  final Resonance resonance;

  /// Actualiza el comportamiento de la IA
  void update(double dt) {
    switch (resonance.state) {
      case ResonanceState.erratic:
        _updateErraticBehavior(dt);
      case ResonanceState.hunting:
        _updateHuntingBehavior(dt);
      case ResonanceState.dead:
        // Sin comportamiento
        break;
    }
  }

  /// Comportamiento errático: movimiento aleatorio
  void _updateErraticBehavior(double dt) {
    // Actualizar timer de cambio de dirección
    resonance.directionChangeTimer += dt;

    // Cambiar dirección periódicamente
    if (resonance.directionChangeTimer >=
        Resonance.directionChangeInterval) {
      resonance.directionChangeTimer = 0;
      resonance.targetDirection = _randomDirection();
    }

    // Aplicar velocidad en dirección objetivo
    final targetVelocity =
        resonance.targetDirection * Resonance.erraticSpeed;
    // Interpolación manual (lerp en Flame es void)
    resonance.velocity = Vector2(
      resonance.velocity.x + (targetVelocity.x - resonance.velocity.x) * 0.1,
      resonance.velocity.y + (targetVelocity.y - resonance.velocity.y) * 0.1,
    );
  }

  /// Comportamiento de caza: perseguir última posición conocida del jugador
  void _updateHuntingBehavior(double dt) {
    // Actualizar timer de caza
    resonance.huntingTimer += dt;

    // Si pierde al jugador por mucho tiempo, volver a errático
    if (resonance.huntingTimer >= Resonance.huntingTimeout) {
      resonance.state = ResonanceState.erratic;
      resonance.lastKnownPlayerPosition = null;
      resonance.targetDirection = _randomDirection();
      return;
    }

    // Si tiene última posición conocida, moverse hacia ella
    if (resonance.lastKnownPlayerPosition != null) {
      final direction = (resonance.lastKnownPlayerPosition! - resonance.position)
          .normalized();
      final targetVelocity = direction * Resonance.huntingSpeed;

      // Interpolación más agresiva en modo caza (manual)
      resonance.velocity = Vector2(
        resonance.velocity.x + (targetVelocity.x - resonance.velocity.x) * 0.2,
        resonance.velocity.y + (targetVelocity.y - resonance.velocity.y) * 0.2,
      );

      // Si llegó cerca de la última posición, volver a errático
      final distanceToTarget =
          resonance.position.distanceTo(resonance.lastKnownPlayerPosition!);
      if (distanceToTarget < 20) {
        resonance.state = ResonanceState.erratic;
        resonance.lastKnownPlayerPosition = null;
        resonance.targetDirection = _randomDirection();
      }
    }
  }

  /// Genera una dirección aleatoria normalizada
  Vector2 _randomDirection() {
    final random = math.Random();
    final angle = random.nextDouble() * math.pi * 2;
    return Vector2(math.cos(angle), math.sin(angle));
  }

  /// Verifica si puede detectar al jugador (línea de visión)
  bool canSeePlayer(Vector2 playerPosition) {
    if (resonance.state == ResonanceState.dead) return false;

    final distance = resonance.position.distanceTo(playerPosition);

    // Solo puede "ver" (oír) en rango de detección
    if (distance > Resonance.detectionRange) return false;

    // TODO: Implementar raycasting para verificar que no hay paredes
    // Por ahora, detección simple por distancia
    return true;
  }

  /// Calcula la distancia al jugador
  double distanceToPlayer(Vector2 playerPosition) {
    return resonance.position.distanceTo(playerPosition);
  }
}
