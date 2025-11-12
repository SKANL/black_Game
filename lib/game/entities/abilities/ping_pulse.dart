import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flutter/painting.dart';

/// Representa un pulso de ecolocalización (Ping) expandiéndose desde el jugador
class PingPulse extends Component {
  PingPulse({
    required this.centerPosition,
    this.maxRadius = 150,
    this.duration = 0.6,
    this.onWallHit,
  });

  /// Posición del centro del pulso
  final Vector2 centerPosition;

  /// Radio máximo que alcanzará el pulso
  final double maxRadius;

  /// Duración total de la animación en segundos
  final double duration;

  /// Callback cuando el pulso golpea una pared
  final void Function(Vector2)? onWallHit;

  /// Lista de paredes que han sido golpeadas por este ping
  final Set<int> hitWalls = {};

  /// Tiempo transcurrido
  double _elapsed = 0;

  /// Radio actual del pulso
  double get currentRadius =>
      ((_elapsed / duration) * maxRadius).clamp(0, maxRadius);

  /// Opacidad actual (se desvanece al final)
  double get currentAlpha {
    final progress = _elapsed / duration;
    // Fade out en los últimos 0.2 segundos
    if (progress > 0.8) {
      return (1 - progress) / 0.2;
    }
    return 1;
  }

  /// Si el pulso ha completado su animación
  bool get isComplete => _elapsed >= duration;

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    // Dibujar el círculo expansivo del pulso (COLOR BLANCO para revelación)
    final paint = Paint()
      ..color = Color.fromARGB(
        (currentAlpha * 200).toInt(),
        255,
        255,
        255,
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    canvas.drawCircle(
      centerPosition.toOffset(),
      currentRadius,
      paint,
    );

    // Dibujar líneas radiales para efecto de onda (también blancas)
    const rayCount = 12;
    final rayPaint = Paint()
      ..color = Color.fromARGB(
        (currentAlpha * 100).toInt(),
        255,
        255,
        255,
      )
      ..strokeWidth = 1;

    for (var i = 0; i < rayCount; i++) {
      final angle = (i / rayCount) * 2 * math.pi;
      final startRadius = currentRadius * 0.7;
      final startX = centerPosition.x + math.cos(angle) * startRadius;
      final startY = centerPosition.y + math.sin(angle) * startRadius;
      final endX = centerPosition.x + math.cos(angle) * currentRadius;
      final endY = centerPosition.y + math.sin(angle) * currentRadius;

      canvas.drawLine(
        Offset(startX, startY),
        Offset(endX, endY),
        rayPaint,
      );
    }
  }
}
