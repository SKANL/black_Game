import 'package:flutter/material.dart';

/// Muestra el contador de cargas de Shockwave
class ChargeDisplay extends StatelessWidget {
  const ChargeDisplay({
    required this.currentCharges,
    required this.maxCharges,
    super.key,
  });

  /// Cargas actuales
  final int currentCharges;

  /// Cargas máximas
  final int maxCharges;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 20,
      right: 20,
      child: CustomPaint(
        painter: ChargeDisplayPainter(
          currentCharges: currentCharges,
          maxCharges: maxCharges,
        ),
        size: const Size(120, 60),
      ),
    );
  }
}

class ChargeDisplayPainter extends CustomPainter {
  ChargeDisplayPainter({
    required this.currentCharges,
    required this.maxCharges,
  });

  final int currentCharges;
  final int maxCharges;

  @override
  void paint(Canvas canvas, Size size) {
    // Fondo del panel
    final backgroundPaint = Paint()
      ..color = const Color.fromARGB(150, 20, 20, 40)
      ..style = PaintingStyle.fill;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.width, size.height),
        const Radius.circular(10),
      ),
      backgroundPaint,
    );

    // Borde del panel
    final borderPaint = Paint()
      ..color = const Color.fromARGB(200, 100, 200, 255)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.width, size.height),
        const Radius.circular(10),
      ),
      borderPaint,
    );

    // Dibujar etiqueta
    _drawLabel(canvas, size);

    // Dibujar indicadores de carga
    _drawChargeIndicators(canvas, size);
  }

  void _drawLabel(Canvas canvas, Size size) {
    const labelText = 'RUPTURA';
    final textPainter = TextPainter(
      text: const TextSpan(
        text: labelText,
        style: TextStyle(
          color: Color.fromARGB(255, 100, 200, 255),
          fontSize: 11,
          fontWeight: FontWeight.bold,
          letterSpacing: 1,
        ),
      ),
      textDirection: TextDirection.ltr,
    );

    textPainter
      ..layout()
      ..paint(
        canvas,
        Offset(
          (size.width - textPainter.width) / 2,
          8,
        ),
      );
  }

  void _drawChargeIndicators(Canvas canvas, Size size) {
    const chargeRadius = 6.0;
    const spacing = 18.0;
    final startX = (size.width - (maxCharges * spacing - 8)) / 2;
    final centerY = size.height - 15;

    for (var i = 0; i < maxCharges; i++) {
      final x = startX + (i * spacing);

      // Fondo del indicador
      final backgroundPaint = Paint()
        ..color = const Color.fromARGB(80, 100, 150, 200)
        ..style = PaintingStyle.fill;

      canvas.drawCircle(Offset(x, centerY), chargeRadius, backgroundPaint);

      // Indicador de carga actual
      if (i < currentCharges) {
        final chargePaint = Paint()
          ..color = const Color.fromARGB(255, 100, 200, 255)
          ..style = PaintingStyle.fill;

        canvas.drawCircle(Offset(x, centerY), chargeRadius, chargePaint);
      }

      // Borde
      final borderPaint = Paint()
        ..color = const Color.fromARGB(150, 100, 200, 255)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1;

      canvas.drawCircle(Offset(x, centerY), chargeRadius, borderPaint);
    }
  }

  @override
  bool shouldRepaint(ChargeDisplayPainter oldDelegate) {
    return oldDelegate.currentCharges != currentCharges;
  }
}
