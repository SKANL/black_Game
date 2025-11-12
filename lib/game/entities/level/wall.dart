import 'package:flame/components.dart';
import 'package:flutter/painting.dart';

/// Representa una pared en el nivel
class Wall extends PositionComponent {
  Wall({
    required Vector2 position,
    required Vector2 size,
    this.isFragile = false,
    this.isDestructible = true,
  }) : super(
    position: position,
    size: size,
    anchor: Anchor.topLeft,
  );

  /// Si es verdadero, esta pared se puede destruir con shockwave
  final bool isFragile;

  /// Puede ser destruida
  final bool isDestructible;

  /// Si la pared está revelada (visible) - CEGUERA DEL JUGADOR: inicia invisible
  bool _isRevealed = false;

  /// Duración de la revelación temporal
  double _revealTimer = 0;

  /// Alpha para efecto de iluminación temporal
  double _illuminationAlpha = 1;

  /// Duración del efecto de iluminación
  static const _illuminationDuration = 0.3;
  double _illuminationTimer = 0;

  /// Llamado cuando el ping la alcanza
  void onPingHit() {
    _illuminationTimer = _illuminationDuration;
    // Revelar la pared temporalmente
    _setTemporarilyRevealed(0.6);
  }

  /// Llamado cuando el shockwave la alcanza
  void onShockwaveHit() {
    if (isDestructible && isFragile) {
      removeFromParent();
    } else if (isDestructible && !isFragile) {
      // Efecto de destello para pared resistente
      _illuminationTimer = _illuminationDuration * 0.5;
    }
    // Revelar la pared temporalmente
    _setTemporarilyRevealed(0.5);
  }

  /// Revela la pared de forma temporal
  void _setTemporarilyRevealed(double duration) {
    _isRevealed = true;
    _revealTimer = duration;
  }

  /// Revela la pared permanentemente
  void setRevealed(bool revealed) {
    _isRevealed = revealed;
    _revealTimer = double.infinity; // No expirar si se revela permanentemente
  }

  /// Obtiene el color de la pared basado en su estado
  Color getColor() {
    // CEGUERA DEL JUGADOR: Si no está revelada, retornar transparente
    if (!_isRevealed) {
      return const Color.fromARGB(0, 0, 0, 0); // Completamente transparente (invisible)
    }

    // Cuando se revela, usar color BLANCO para todas las paredes
    final baseColor = const Color.fromARGB(255, 255, 255, 255); // Blanco puro

    // Aplicar iluminación temporal
    if (_illuminationTimer > 0) {
      final brightness = 0.5 + (_illuminationAlpha * 0.5);
      return baseColor.withValues(alpha: brightness);
    }

    return baseColor;
  }

  @override
  void update(double dt) {
    super.update(dt);

    // Actualizar temporizador de iluminación
    if (_illuminationTimer > 0) {
      _illuminationTimer -= dt;
      _illuminationAlpha =
          (_illuminationTimer / _illuminationDuration).clamp(0, 1);
    }

    // Actualizar temporizador de revelación
    if (_revealTimer > 0 && _revealTimer != double.infinity) {
      _revealTimer -= dt;
      if (_revealTimer <= 0) {
        _isRevealed = false;
      }
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    final paint = Paint()..color = getColor();

    // Dibujar rectángulo de la pared
    canvas.drawRect(size.toRect(), paint);

    // Dibujar borde sutil
    final borderPaint = Paint()
      ..color = const Color.fromARGB(80, 100, 200, 255)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    canvas.drawRect(size.toRect(), borderPaint);
  }
}
