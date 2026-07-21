import 'dart:math';
import 'package:flutter/material.dart';

/// Fondo texturizado cyberpunk con grid de circuitos neón.
/// Se usa como capa base en todas las pantallas principales.
class NeonBackground extends StatefulWidget {
  final Widget child;
  const NeonBackground({super.key, required this.child});

  @override
  State<NeonBackground> createState() => _NeonBackgroundState();
}

class _NeonBackgroundState extends State<NeonBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Base color ultra oscuro
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF050508),
                Color(0xFF0A0A10),
                Color(0xFF050510),
              ],
            ),
          ),
        ),
        // Grid texturizado animado
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return CustomPaint(
              painter: _CyberpunkGridPainter(
                animationValue: _controller.value,
              ),
              size: Size.infinite,
            );
          },
        ),
        // Contenido
        widget.child,
      ],
    );
  }
}

class _CyberpunkGridPainter extends CustomPainter {
  final double animationValue;

  _CyberpunkGridPainter({required this.animationValue});

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = const Color(0xFF00FFFF).withValues(alpha: 0.04)
      ..strokeWidth = 0.5
      ..style = PaintingStyle.stroke;


    const double spacing = 40.0;

    // Líneas horizontales
    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Líneas verticales
    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }

    // Puntos de intersección con glow animado
    final dotPaint = Paint()
      ..style = PaintingStyle.fill;

    for (double x = 0; x < size.width; x += spacing) {
      for (double y = 0; y < size.height; y += spacing) {
        // Solo algunos puntos brillan (patrón pseudo-aleatorio)
        final hash = (x * 7 + y * 13).toInt() % 5;
        if (hash == 0) {
          final phase = (x + y) / (size.width + size.height);
          final pulse = (sin((animationValue * 2 * pi) + (phase * 4 * pi)) + 1) / 2;
          final opacity = 0.1 + pulse * 0.25;
          final radius = 1.5 + pulse * 1.5;

          dotPaint.color = const Color(0xFF00FFFF).withValues(alpha: opacity);
          canvas.drawCircle(Offset(x, y), radius, dotPaint);

          // Glow exterior
          if (pulse > 0.5) {
            dotPaint.color = const Color(0xFF00FFFF).withValues(alpha: opacity * 0.3);
            dotPaint.maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
            canvas.drawCircle(Offset(x, y), radius * 2, dotPaint);
            dotPaint.maskFilter = null;
          }
        }
      }
    }

    // Líneas "circuito" horizontales - trazos que se mueven lentamente
    final circuitPaint = Paint()
      ..color = const Color(0xFF00FFFF).withValues(alpha: 0.06)
      ..strokeWidth = 1.0
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1);

    for (int i = 0; i < 3; i++) {
      final yPos = size.height * (0.2 + i * 0.3);
      final xOffset = (animationValue * size.width * 0.5) + (i * size.width * 0.3);
      final startX = xOffset % size.width;
      final endX = (startX + size.width * 0.15) % size.width;

      if (startX < endX) {
        canvas.drawLine(Offset(startX, yPos), Offset(endX, yPos), circuitPaint);
      }
    }

    // Líneas verticales "circuito" que se desplazan
    for (int i = 0; i < 2; i++) {
      final xPos = size.width * (0.3 + i * 0.4);
      final yOffset = (animationValue * size.height * 0.3) + (i * size.height * 0.4);
      final startY = yOffset % size.height;
      final endY = (startY + size.height * 0.1) % size.height;

      if (startY < endY) {
        canvas.drawLine(Offset(xPos, startY), Offset(xPos, endY), circuitPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CyberpunkGridPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue;
  }
}
