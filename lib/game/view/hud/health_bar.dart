import 'package:flutter/material.dart';

/// Barra de salud del jugador
///
/// Muestra la salud actual del jugador (Sujeto 7) con una barra
/// horizontal que decrece cuando recibe daño.
class HealthBar extends StatelessWidget {
  const HealthBar({
    required this.currentHealth,
    required this.maxHealth,
    super.key,
  });

  final double currentHealth;
  final double maxHealth;

  @override
  Widget build(BuildContext context) {
    final healthPercentage = (currentHealth / maxHealth).clamp(0.0, 1.0);

    // Color que cambia según la salud
    Color barColor;
    if (healthPercentage > 0.6) {
      barColor = Colors.green;
    } else if (healthPercentage > 0.3) {
      barColor = Colors.orange;
    } else {
      barColor = Colors.red;
    }

    return Container(
      width: 200,
      height: 20,
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.5),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white.withOpacity(0.3), width: 2),
      ),
      child: Stack(
        children: [
          // Barra de salud
          Padding(
            padding: const EdgeInsets.all(2),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 196 * healthPercentage,
                height: 16,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      barColor,
                      barColor.withOpacity(0.7),
                    ],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                ),
              ),
            ),
          ),
          // Texto de salud
          Center(
            child: Text(
              '${currentHealth.toInt()} / ${maxHealth.toInt()}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                shadows: [
                  Shadow(
                    color: Colors.black,
                    blurRadius: 2,
                    offset: Offset(1, 1),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
