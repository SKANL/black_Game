// ignore_for_file: discarded_futures
// discarded_futures: Intentional fire-and-forget for animation state changes

import 'package:flutter/material.dart';

/// Circular button for activating abilities.

/// Botón circular para activar habilidades
class AbilityButton extends StatefulWidget {
  const AbilityButton({
    required this.label,
    required this.icon,
    required this.onPressed,
    super.key,
    this.enabled = true,
    this.color = const Color.fromARGB(200, 100, 200, 255),
    this.radius = 35,
  });

  /// Etiqueta del botón
  final String label;

  /// Icono o símbolo a mostrar
  final String icon;

  /// Callback cuando se presiona
  final VoidCallback onPressed;

  /// Si el botón está habilitado
  final bool enabled;

  /// Color del botón
  final Color color;

  /// Radio del botón
  final double radius;

  @override
  State<AbilityButton> createState() => _AbilityButtonState();
}

class _AbilityButtonState extends State<AbilityButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _pressController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _pressController = AnimationController(
      duration: const Duration(milliseconds: 100),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 1, end: 0.85).animate(
      CurvedAnimation(parent: _pressController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pressController.dispose();
    super.dispose();
  }

  void _onPressed() {
    if (!widget.enabled) return;

    // Usar listener para evitar future descartado
    void statusListener(AnimationStatus status) {
      if (status == AnimationStatus.completed) {
        _pressController
          ..removeStatusListener(statusListener)
          ..reverse();
      }
    }

    _pressController
      ..addStatusListener(statusListener)
      ..forward();

    widget.onPressed();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _onPressed,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: CustomPaint(
          painter: AbilityButtonPainter(
            enabled: widget.enabled,
            color: widget.color,
            label: widget.label,
            icon: widget.icon,
          ),
          size: Size(widget.radius * 2, widget.radius * 2),
        ),
      ),
    );
  }
}

class AbilityButtonPainter extends CustomPainter {
  AbilityButtonPainter({
    required this.enabled,
    required this.color,
    required this.label,
    required this.icon,
  });

  final bool enabled;
  final Color color;
  final String label;
  final String icon;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Fondo del botón
    final backgroundPaint = Paint()
      ..color = enabled ? color : color.withValues(alpha: 0.3)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(center, radius, backgroundPaint);

    // Borde del botón
    final borderPaint = Paint()
      ..color = enabled
          ? const Color.fromARGB(255, 255, 255, 255)
          : const Color.fromARGB(100, 200, 200, 200)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    canvas.drawCircle(center, radius, borderPaint);

    // Dibujar símbolo/icono
    _drawIcon(canvas, center, icon);

    // Dibujar etiqueta debajo
    _drawLabel(canvas, center, label, radius);
  }

  void _drawIcon(Canvas canvas, Offset center, String iconText) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: iconText,
        style: TextStyle(
          color: enabled
              ? const Color.fromARGB(255, 255, 255, 255)
              : const Color.fromARGB(150, 200, 200, 200),
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );

    textPainter
      ..layout()
      ..paint(
        canvas,
        Offset(
          center.dx - textPainter.width / 2,
          center.dy - textPainter.height / 2 - 5,
        ),
      );
  }

  void _drawLabel(
    Canvas canvas,
    Offset center,
    String labelText,
    double radius,
  ) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: labelText,
        style: TextStyle(
          color: enabled
              ? const Color.fromARGB(200, 255, 255, 255)
              : const Color.fromARGB(100, 200, 200, 200),
          fontSize: 10,
          fontWeight: FontWeight.w500,
        ),
      ),
      textDirection: TextDirection.ltr,
    );

    textPainter
      ..layout()
      ..paint(
        canvas,
        Offset(
          center.dx - textPainter.width / 2,
          center.dy + radius * 0.6,
        ),
      );
  }

  @override
  bool shouldRepaint(AbilityButtonPainter oldDelegate) {
    return oldDelegate.enabled != enabled;
  }
}
