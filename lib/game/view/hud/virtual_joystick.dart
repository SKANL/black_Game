import 'package:flutter/material.dart';

/// Joystick virtual para movimiento del jugador
class VirtualJoystick extends StatefulWidget {
  const VirtualJoystick({
    required this.onDirectionChanged,
    required this.onReleased,
    super.key,
  });

  /// Callback cuando cambia la dirección
  final void Function(Offset) onDirectionChanged;

  /// Callback cuando se suelta el joystick
  final void Function() onReleased;

  @override
  State<VirtualJoystick> createState() => _VirtualJoystickState();
}

class _VirtualJoystickState extends State<VirtualJoystick> {
  Offset? _knobPosition; // Nullable para detectar estado de reposo
  late Offset _basePosition;
  late double _baseRadius;
  late double _knobRadius;

  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _baseRadius = 50;
    _knobRadius = 20;
    // Inicializar en el centro del widget (coordenadas locales del canvas)
    _basePosition = Offset(_baseRadius + 10, _baseRadius + 10);
    // NO inicializar knobPosition - dejarlo null para indicar estado de reposo
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 20,
      left: 20,
      child: GestureDetector(
        onPanStart: (details) {
          setState(() {
            _isPressed = true;
            // Centrar el knob al empezar a tocar
            _knobPosition = _basePosition;
          });
        },
        onPanUpdate: (details) {
          setState(() {
            // Convertir coordenadas globales a locales relativas a la base
            // El CustomPaint tiene un tamaño específico
            final localPosition = details.localPosition;
            
            final delta = localPosition - _basePosition;
            final distance = delta.distance;

            if (distance > _baseRadius) {
              _knobPosition =
                  _basePosition + (delta / distance) * _baseRadius;
            } else {
              _knobPosition = localPosition;
            }

            // Enviar dirección normalizada
            final normalizedDelta = distance > 0
                ? delta / distance
                : Offset.zero;
            widget.onDirectionChanged(normalizedDelta);
          });
        },
        onPanEnd: (details) {
          setState(() {
            _isPressed = false;
            _knobPosition = null; // Resetear a null = estado de reposo
          });
          widget.onReleased();
        },
        child: CustomPaint(
          painter: JoystickPainter(
            basePosition: _basePosition,
            knobPosition: _knobPosition,
            baseRadius: _baseRadius,
            knobRadius: _knobRadius,
            isPressed: _isPressed,
          ),
          size: Size(
            _baseRadius * 2 + 20,
            _baseRadius * 2 + 20,
          ),
        ),
      ),
    );
  }
}

class JoystickPainter extends CustomPainter {
  JoystickPainter({
    required this.basePosition,
    required this.knobPosition,
    required this.baseRadius,
    required this.knobRadius,
    required this.isPressed,
  });

  final Offset basePosition;
  final Offset? knobPosition; // Nullable: null = estado de reposo (centrado)
  final double baseRadius;
  final double knobRadius;
  final bool isPressed;

  @override
  void paint(Canvas canvas, Size size) {
    // El canvas ya tiene su propio sistema de coordenadas local
    // No necesitamos ajustar, usamos las posiciones locales directamente

    // Dibujar base del joystick
    final basePaint = Paint()
      ..color = const Color.fromARGB(80, 100, 200, 255)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(basePosition, baseRadius, basePaint);

    // Borde de la base
    final borderPaint = Paint()
      ..color = const Color.fromARGB(150, 100, 200, 255)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    canvas.drawCircle(basePosition, baseRadius, borderPaint);

    // Calcular posición del knob
    // Si knobPosition es null, el knob está en reposo (centrado)
    final effectiveKnobPosition = knobPosition ?? basePosition;
    
    // Calcular posición del knob relativa a la base
    final delta = effectiveKnobPosition - basePosition;
    final distance = delta.distance;
    Offset adjustedKnobPosition;

    if (distance > baseRadius) {
      adjustedKnobPosition =
          basePosition + (delta / distance) * baseRadius;
    } else {
      adjustedKnobPosition = effectiveKnobPosition;
    }

    // Dibujar knob
    final knobPaint = Paint()
      ..color = isPressed
          ? const Color.fromARGB(200, 100, 200, 255)
          : const Color.fromARGB(150, 100, 200, 255)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(adjustedKnobPosition, knobRadius, knobPaint);

    // Borde del knob
    final knobBorderPaint = Paint()
      ..color = const Color.fromARGB(255, 255, 255, 255)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    canvas.drawCircle(adjustedKnobPosition, knobRadius, knobBorderPaint);
  }

  @override
  bool shouldRepaint(JoystickPainter oldDelegate) {
    return oldDelegate.knobPosition != knobPosition ||
        oldDelegate.isPressed != isPressed;
  }
}
