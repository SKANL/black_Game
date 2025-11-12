import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flutter/painting.dart';

/// Representa un Núcleo Resonante - La esencia de una Resonancia derrotada
///
/// Los Núcleos Resonantes son la manifestación física de la energía sónica
/// contenida en una Resonancia. Cuando el jugador los absorbe:
/// - Restaura 1 carga de Shockwave
/// - Aumenta la Radiación Sónica del jugador
/// - Reproduce un "Eco Narrativo" (fragmento de memoria de la Resonancia)
///
/// Visualmente: Esfera cyan brillante con pulsación constante
class ResonantCore extends PositionComponent with HasGameReference {
  ResonantCore({
    required Vector2 position,
  }) : super(
          position: position,
          size: Vector2.all(coreRadius * 2),
          anchor: Anchor.center,
        );

  /// Radio del núcleo
  static const coreRadius = 3.0;

  /// Radio de detección (el jugador puede absorberlo desde esta distancia)
  static const collectionRadius = 15.0;

  /// Radiación sónica que aporta al ser absorbido
  static const radiationIncrease = 5.0;

  // Estado
  bool isCollected = false;

  // Timer para animación de pulsación
  double _pulseTimer = 0;

  // Timer de vida (para auto-destrucción si no se recoge)
  double _lifetimeTimer = 0;
  static const maxLifetime = 30.0; // 30 segundos antes de desaparecer

  @override
  void update(double dt) {
    super.update(dt);

    if (isCollected) return;

    // Actualizar timer de pulsación
    _pulseTimer += dt;

    // Actualizar timer de vida
    _lifetimeTimer += dt;
    if (_lifetimeTimer >= maxLifetime) {
      // Desaparecer con efecto de fade
      removeFromParent();
    }
  }

  /// Marca el núcleo como colectado y lo remueve del juego
  void collect() {
    if (isCollected) return;
    isCollected = true;
    removeFromParent();
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    if (isCollected) return;

    // Calcular opacidad basada en tiempo de vida restante
    double opacity = 1.0;
    if (_lifetimeTimer > maxLifetime - 5) {
      // Fade out en los últimos 5 segundos
      opacity = (maxLifetime - _lifetimeTimer) / 5.0;
    }

    // Pulsación (escala entre 0.8 y 1.2)
    final pulseScale = 1.0 + math.sin(_pulseTimer * 3.0) * 0.2;
    final actualRadius = coreRadius * pulseScale;

    // Color base: Cyan brillante (contrasta con rojo de Resonancias)
    const coreColor = Color.fromARGB(255, 0, 200, 200);

    // Núcleo interno (cyan sólido)
    final corePaint = Paint()
      ..color = coreColor.withOpacity(opacity)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset.zero, actualRadius, corePaint);

    // Aura externa brillante (glow effect)
    final auraPaint = Paint()
      ..color = Color.fromARGB(
        (150 * opacity).toInt(),
        0,
        255,
        255,
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final auraRadius = actualRadius + 3;
    canvas.drawCircle(Offset.zero, auraRadius, auraPaint);

    // Partículas orbitales (efecto de energía)
    _renderOrbitalParticles(canvas, opacity);

    // Indicador de rango de colección (anillo pulsante)
    if (_lifetimeTimer < 2.0) {
      // Solo visible al inicio
      _renderCollectionRing(canvas, opacity * (1.0 - _lifetimeTimer / 2.0));
    }
  }

  /// Renderiza partículas orbitando el núcleo
  void _renderOrbitalParticles(Canvas canvas, double opacity) {
    final particlePaint = Paint()
      ..color = Color.fromARGB(
        (200 * opacity).toInt(),
        100,
        255,
        255,
      )
      ..style = PaintingStyle.fill;

    // 4 partículas orbitando
    for (var i = 0; i < 4; i++) {
      final angle = (_pulseTimer * 2 + i * math.pi / 2) % (math.pi * 2);
      final orbitRadius = coreRadius + 5;
      final x = math.cos(angle) * orbitRadius;
      final y = math.sin(angle) * orbitRadius;

      canvas.drawCircle(Offset(x, y), 1.5, particlePaint);
    }
  }

  /// Renderiza anillo indicando rango de colección
  void _renderCollectionRing(Canvas canvas, double opacity) {
    final ringPaint = Paint()
      ..color = Color.fromARGB(
        (80 * opacity).toInt(),
        0,
        255,
        255,
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    canvas.drawCircle(Offset.zero, collectionRadius, ringPaint);
  }

  /// Verifica si el jugador está en rango de colección
  bool isPlayerInRange(Vector2 playerPosition) {
    final distance = position.distanceTo(playerPosition);
    return distance <= collectionRadius;
  }
}
