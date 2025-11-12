import 'package:flutter/material.dart';
import 'package:game_black/game/systems/radiation_system.dart';

/// Medidor de radiación sónica
///
/// Muestra el nivel de radiación sónica acumulada por el jugador.
/// La radiación aumenta al absorber Núcleos Resonantes y representa
/// la corrupción mental del Sujeto 7.
///
/// Colores según nivel:
/// - Verde: 0-30 (Normal)
/// - Amarillo: 30-60 (Leve)
/// - Naranja: 60-80 (Moderado)
/// - Rojo: 80-100 (Severo)
/// - Rojo pulsante: >100 (Corrupción total)
class RadiationMeter extends StatelessWidget {
  const RadiationMeter({
    required this.currentRadiation,
    required this.maxRadiation,
    super.key,
  });

  final double currentRadiation;
  final double maxRadiation;

  @override
  Widget build(BuildContext context) {
    final radiationPercentage = (currentRadiation / maxRadiation).clamp(0.0, 1.2);

    // Color que cambia según el nivel de radiación
    Color meterColor;
    String warningText = '';

    if (currentRadiation < RadiationSystem.lightRadiationThreshold) {
      meterColor = Colors.green;
    } else if (currentRadiation < RadiationSystem.moderateRadiationThreshold) {
      meterColor = Colors.yellow;
    } else if (currentRadiation < RadiationSystem.severeRadiationThreshold) {
      meterColor = Colors.orange;
      warningText = '⚠️ RADIACIÓN MODERADA';
    } else if (currentRadiation < RadiationSystem.maxSafeRadiation) {
      meterColor = Colors.red;
      warningText = '⚠️ PELIGRO: RADIACIÓN SEVERA';
    } else {
      meterColor = Colors.red;
      warningText = '☢️ CORRUPCIÓN INMINENTE';
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Medidor circular
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.black.withOpacity(0.5),
            border: Border.all(
              color: meterColor.withOpacity(0.5),
              width: 3,
            ),
          ),
          child: Stack(
            children: [
              // Círculo de progreso
              Center(
                child: SizedBox(
                  width: 70,
                  height: 70,
                  child: AnimatedBuilder(
                    animation: AlwaysStoppedAnimation(radiationPercentage),
                    builder: (context, child) {
                      return CircularProgressIndicator(
                        value: radiationPercentage,
                        strokeWidth: 8,
                        backgroundColor: Colors.grey.withOpacity(0.2),
                        valueColor: AlwaysStoppedAnimation<Color>(meterColor),
                      );
                    },
                  ),
                ),
              ),
              // Texto del porcentaje
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${currentRadiation.toInt()}',
                      style: TextStyle(
                        color: meterColor,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        shadows: const [
                          Shadow(
                            color: Colors.black,
                            blurRadius: 3,
                            offset: Offset(1, 1),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      'RAD',
                      style: TextStyle(
                        color: meterColor.withOpacity(0.7),
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        // Advertencia de texto (solo si hay peligro)
        if (warningText.isNotEmpty) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: meterColor.withOpacity(0.2),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: meterColor, width: 1),
            ),
            child: Text(
              warningText,
              style: TextStyle(
                color: meterColor,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
