import 'package:flame/components.dart';

/// Cámara que sigue al jugador con suavizado
class SmoothCamera extends CameraComponent {
  SmoothCamera({
    required World world,
    this.smoothingFactor = 0.12,
  }) : super(world: world);

  /// Velocidad de suavizado (0 = sin suavizado, 1 = muy suave)
  final double smoothingFactor;

  /// Posición objetivo
  late Vector2 _targetPosition;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    _targetPosition = Vector2.zero();
  }

  /// Actualiza la posición objetivo hacia la que debe moverse la cámara
  void lookAt(Vector2 target) {
    _targetPosition = target;
  }

  @override
  void update(double dt) {
    super.update(dt);

    // Interpolar posición actual hacia la posición objetivo
    final currentPos = viewfinder.position;
    final dx = (_targetPosition.x - currentPos.x) * smoothingFactor;
    final dy = (_targetPosition.y - currentPos.y) * smoothingFactor;
    viewfinder.position = Vector2(currentPos.x + dx, currentPos.y + dy);
  }
}
