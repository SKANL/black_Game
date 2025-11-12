import 'package:flutter/material.dart';
import 'package:game_black/game/view/hud/ability_button.dart';
import 'package:game_black/game/view/hud/charge_display.dart';
import 'package:game_black/game/view/hud/health_bar.dart';
import 'package:game_black/game/view/hud/radiation_meter.dart';
import 'package:game_black/game/view/hud/virtual_joystick.dart';

/// HUD Overlay que contiene todos los controles
class GameHUD extends StatelessWidget {
  const GameHUD({
    required this.onJoystickChanged,
    required this.onJoystickReleased,
    required this.onPingPressed,
    required this.onShockwavePressed,
    required this.shockwaveCharges,
    required this.maxShockwaveCharges,
    required this.currentHealth,
    required this.maxHealth,
    required this.currentRadiation,
    required this.maxRadiation,
    this.currentLevel = 1,
    super.key,
  });

  /// Callback para movimiento del joystick
  final void Function(Offset) onJoystickChanged;

  /// Callback cuando se suelta el joystick
  final VoidCallback onJoystickReleased;

  /// Callback para activar Ping
  final VoidCallback onPingPressed;

  /// Callback para activar Shockwave
  final VoidCallback onShockwavePressed;

  /// Cargas actuales de Shockwave
  final int shockwaveCharges;

  /// Cargas máximas
  final int maxShockwaveCharges;

  /// Salud actual del jugador
  final double currentHealth;

  /// Salud máxima del jugador
  final double maxHealth;

  /// Radiación actual del jugador
  final double currentRadiation;

  /// Radiación máxima antes de corrupción
  final double maxRadiation;

  /// Nivel actual del juego
  final int currentLevel;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Barra de salud (esquina superior izquierda)
        Positioned(
          top: 20,
          left: 20,
          child: HealthBar(
            currentHealth: currentHealth,
            maxHealth: maxHealth,
          ),
        ),

        // Medidor de radiación (esquina superior central)
        Positioned(
          top: 10,
          left: 0,
          right: 0,
          child: Center(
            child: RadiationMeter(
              currentRadiation: currentRadiation,
              maxRadiation: maxRadiation,
            ),
          ),
        ),

        // Indicador de nivel (superior derecha, a la izquierda del ChargeDisplay)
        Positioned(
          top: 20,
          right: 220,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.black.withAlpha(150),
              border: Border.all(color: Colors.cyan.withAlpha(150), width: 2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'NIVEL $currentLevel',
              style: const TextStyle(
                color: Colors.cyan,
                fontSize: 16,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
          ),
        ),

        // Joystick (esquina inferior izquierda)
        VirtualJoystick(
          onDirectionChanged: onJoystickChanged,
          onReleased: onJoystickReleased,
        ),

        // Botones de habilidades (esquina inferior derecha)
        Positioned(
          bottom: 20,
          right: 20,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Botón Ping (arriba)
              Padding(
                padding: const EdgeInsets.only(bottom: 15),
                child: AbilityButton(
                  label: 'PING',
                  icon: '◈',
                  onPressed: onPingPressed,
                ),
              ),

              // Botón Shockwave (abajo)
              AbilityButton(
                label: 'RUPTURA',
                icon: '✦',
                onPressed: onShockwavePressed,
                enabled: shockwaveCharges > 0,
                color: const Color.fromARGB(200, 255, 100, 100),
                radius: 32,
              ),
            ],
          ),
        ),

        // Contador de cargas (esquina superior derecha)
        ChargeDisplay(
          currentCharges: shockwaveCharges,
          maxCharges: maxShockwaveCharges,
        ),
      ],
    );
  }
}
