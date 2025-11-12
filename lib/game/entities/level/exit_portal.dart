import 'dart:math' as math;
import 'package:flame/components.dart';
import 'package:flutter/painting.dart';

/// Portal de salida para avanzar al siguiente nivel
/// 
/// El portal solo se activa cuando el jugador ha colectado
/// suficientes núcleos resonantes.
class ExitPortal extends PositionComponent with HasGameReference {
  ExitPortal({
    required Vector2 position,
    required this.requiredCores,
  }) : super(
          position: position,
          size: Vector2.all(portalRadius * 2),
          anchor: Anchor.center,
        );

  /// Radio del portal
  static const portalRadius = 30.0;

  /// Rango de detección del jugador
  static const activationRange = 50.0;

  /// Núcleos requeridos para activar el portal
  final int requiredCores;

  /// Núcleos colectados actualmente
  int collectedCores = 0;

  /// Si el portal está activo (jugador puede usarlo)
  bool get isActive => collectedCores >= requiredCores;

  /// Timer para animación de pulsación
  double _pulseTimer = 0;

  /// Timer para rotación
  double _rotationTimer = 0;

  @override
  void update(double dt) {
    super.update(dt);

    _pulseTimer += dt;
    _rotationTimer += dt;
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    // Calcular escala de pulsación
    final pulseScale = 1.0 + math.sin(_pulseTimer * 3) * 0.1;

    // Color del portal (cyan si activo, gris si inactivo)
    final portalColor = isActive
        ? const Color.fromARGB(255, 0, 255, 255) // Cyan brillante
        : const Color.fromARGB(100, 100, 100, 100); // Gris apagado

    final paint = Paint()
      ..color = portalColor
      ..style = PaintingStyle.fill;

    // Círculo principal del portal
    canvas.drawCircle(
      Offset(size.x / 2, size.y / 2),
      portalRadius * pulseScale,
      paint,
    );

    // Anillos orbitales (solo si está activo)
    if (isActive) {
      final orbitPaint = Paint()
        ..color = portalColor.withAlpha(150)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;

      // 3 anillos rotativos
      for (var i = 0; i < 3; i++) {
        final orbitRadius = portalRadius * (1.2 + i * 0.3);
        final rotation = _rotationTimer * (1 + i * 0.5);

        canvas
          ..save()
          ..translate(size.x / 2, size.y / 2)
          ..rotate(rotation);

        // Dibujar arco parcial (no círculo completo)
        final rect = Rect.fromCircle(
          center: Offset.zero,
          radius: orbitRadius,
        );

        canvas
          ..drawArc(rect, 0, math.pi * 1.5, false, orbitPaint)
          ..restore();
      }
    }

    // Indicador de progreso (barra circular)
    if (!isActive) {
      final progressPaint = Paint()
        ..color = const Color.fromARGB(200, 0, 255, 255)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4;

      final progress = collectedCores / requiredCores;
      final sweepAngle = progress * math.pi * 2;

      final rect = Rect.fromCircle(
        center: Offset(size.x / 2, size.y / 2),
        radius: portalRadius * 1.5,
      );

      canvas.drawArc(
        rect,
        -math.pi / 2, // Comenzar desde arriba
        sweepAngle,
        false,
        progressPaint,
      );
    }
  }

  /// Verifica si el jugador está en rango para activar el portal
  bool isPlayerInRange(Vector2 playerPosition) {
    final distance = position.distanceTo(playerPosition);
    return distance <= activationRange;
  }

  /// Actualiza el número de núcleos colectados
  void updateCollectedCores(int cores) {
    collectedCores = cores;
  }

  /// Activa el portal (transición de nivel)
  bool tryActivate(Vector2 playerPosition) {
    return isActive && isPlayerInRange(playerPosition);
  }
}
