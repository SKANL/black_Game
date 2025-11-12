import 'package:flame/components.dart';
import 'package:flutter/painting.dart';

/// Representa la onda de choque del Grito (Shockwave)
class ShockwavePulse extends Component {
  ShockwavePulse({
    required this.centerPosition,
    this.maxRadius = 250,
    this.duration = 0.5,
    this.onWallHit,
    this.onWallDestroyed,
  });

  /// Posición del centro de la onda
  final Vector2 centerPosition;

  /// Radio máximo que alcanzará la onda
  final double maxRadius;

  /// Duración total de la animación en segundos
  final double duration;

  /// Callback cuando la onda golpea una pared
  final void Function(Vector2)? onWallHit;

  /// Callback cuando destruye una pared frágil
  final void Function(Vector2)? onWallDestroyed;

  /// Lista de paredes que han sido golpeadas por esta onda
  final Set<int> hitWalls = {};

  /// Tiempo transcurrido
  double _elapsed = 0;

  /// Radio actual de la onda
  double get currentRadius =>
      ((_elapsed / duration) * maxRadius).clamp(0, maxRadius);

  /// Opacidad actual (desvanecimiento rápido)
  double get currentAlpha {
    final progress = _elapsed / duration;
    // Fade out más rápido que el ping
    if (progress > 0.6) {
      return (1 - progress) / 0.4;
    }
    return 1;
  }

  /// Si la onda ha completado su animación
  bool get isComplete => _elapsed >= duration;

  @override
  void update(double dt) {
    super.update(dt);
    _elapsed += dt;
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    // Dibujar el círculo rápido de la onda de choque (COLOR BLANCO para revelación)
    final paint = Paint()
      ..color = Color.fromARGB(
        (currentAlpha * 255).toInt(),
        255,
        255,
        255,
      ) // Blanco para la onda de choque
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    canvas.drawCircle(
      centerPosition.toOffset(),
      currentRadius,
      paint,
    );

    // Dibujar un resplandor interno (también blanco)
    final glowPaint = Paint()
      ..color = Color.fromARGB(
        (currentAlpha * 150).toInt(),
        255,
        255,
        255,
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    canvas.drawCircle(
      centerPosition.toOffset(),
      currentRadius * 0.85,
      glowPaint,
    );

    // Dibujar explosión inicial en el centro (breve) - también blanca
    if (_elapsed < 0.1) {
      final progress = (0.1 - _elapsed) / 0.1;
      final blastPaint = Paint()
        ..color = Color.fromARGB(
          (progress * 255).toInt(),
          255,
          255,
          255,
        )
        ..style = PaintingStyle.fill;

      canvas.drawCircle(
        centerPosition.toOffset(),
        30 * progress,
        blastPaint,
      );
    }
  }
}
