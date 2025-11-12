import 'package:flame/components.dart';

/// Sistema de Radiación Sónica
///
/// Gestiona la radiación acumulada por el jugador al absorber Núcleos Resonantes.
/// La radiación representa la corrupción mental del Sujeto 7 al absorber
/// las esencias de sus "hermanos fallidos".
///
/// Niveles de Radiación:
/// - **0-30**: Normal (sin efectos)
/// - **30-60**: Leve (distorsión audio de fondo)
/// - **60-80**: Moderado (vibración visual del jugador)
/// - **80-100**: Severo (visión distorsionada, ecos interferidos)
/// - **>100**: CORRUPCIÓN TOTAL (Game Over - te conviertes en Resonancia)
class RadiationSystem extends Component {
  RadiationSystem() : super();

  /// Radiación actual (0-100+)
  double currentRadiation = 0;

  /// Radiación máxima antes de corrupción total
  static const maxSafeRadiation = 100.0;

  /// Umbrales de efectos
  static const lightRadiationThreshold = 30.0;
  static const moderateRadiationThreshold = 60.0;
  static const severeRadiationThreshold = 80.0;

  /// Callback cuando la radiación cambia
  void Function(double current, double max)? onRadiationChanged;

  /// Callback cuando ocurre corrupción total (Game Over)
  void Function()? onCorruptionComplete;

  @override
  void update(double dt) {
    super.update(dt);

    // Verificar corrupción total
    if (currentRadiation >= maxSafeRadiation && onCorruptionComplete != null) {
      onCorruptionComplete!();
    }
  }

  /// Aumenta la radiación
  void increaseRadiation(double amount) {
    currentRadiation += amount;
    _notifyRadiationChanged();
  }

  /// Reduce la radiación (mecánica futura: items de purificación)
  void decreaseRadiation(double amount) {
    currentRadiation -= amount;
    if (currentRadiation < 0) currentRadiation = 0;
    _notifyRadiationChanged();
  }

  /// Resetea la radiación a 0
  void reset() {
    currentRadiation = 0;
    _notifyRadiationChanged();
  }

  /// Notifica cambios en la radiación
  void _notifyRadiationChanged() {
    onRadiationChanged?.call(currentRadiation, maxSafeRadiation);
  }

  /// Obtiene el nivel de radiación actual
  RadiationLevel get radiationLevel {
    if (currentRadiation < lightRadiationThreshold) {
      return RadiationLevel.normal;
    } else if (currentRadiation < moderateRadiationThreshold) {
      return RadiationLevel.light;
    } else if (currentRadiation < severeRadiationThreshold) {
      return RadiationLevel.moderate;
    } else if (currentRadiation < maxSafeRadiation) {
      return RadiationLevel.severe;
    } else {
      return RadiationLevel.corruption;
    }
  }

  /// Obtiene el porcentaje de radiación (0.0 - 1.0+)
  double get radiationPercentage => currentRadiation / maxSafeRadiation;

  /// Verifica si está en estado de corrupción
  bool get isCorrupted => currentRadiation >= maxSafeRadiation;

  /// Verifica si está cerca de la corrupción (>80%)
  bool get isNearCorruption => currentRadiation >= severeRadiationThreshold;
}

/// Niveles de radiación sónica
enum RadiationLevel {
  /// 0-30: Sin efectos
  normal,

  /// 30-60: Distorsión audio leve
  light,

  /// 60-80: Efectos visuales y audio moderados
  moderate,

  /// 80-100: Efectos severos, cerca de corrupción
  severe,

  /// >100: Corrupción total (Game Over)
  corruption,
}
