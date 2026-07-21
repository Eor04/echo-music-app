import 'dart:math';
import 'package:flutter/material.dart';

/// Overlay de líneas de escaneo CRT + línea de escaneo que se mueve.
/// Efecto sutil de monitor retro cyberpunk.
class CrtScanlines extends StatefulWidget {
  final double opacity;
  const CrtScanlines({super.key, this.opacity = 0.03});

  @override
  State<CrtScanlines> createState() => _CrtScanlinesState();
}

class _CrtScanlinesState extends State<CrtScanlines>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: _ScanlinePainter(
            animationValue: _controller.value,
            opacity: widget.opacity,
          ),
          size: Size.infinite,
        );
      },
    );
  }
}

class _ScanlinePainter extends CustomPainter {
  final double animationValue;
  final double opacity;

  _ScanlinePainter({required this.animationValue, required this.opacity});

  @override
  void paint(Canvas canvas, Size size) {
    // Líneas de escaneo estáticas (cada 3px)
    final linePaint = Paint()
      ..color = Colors.black.withValues(alpha: opacity)
      ..strokeWidth = 1.0;

    for (double y = 0; y < size.height; y += 3) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
    }

    // Línea de escaneo móvil (más brillante)
    final scanY = animationValue * size.height;
    final scanHeight = 3.0;

    final scanPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.transparent,
          const Color(0xFF00FFFF).withValues(alpha: 0.04),
          const Color(0xFF00FFFF).withValues(alpha: 0.06),
          const Color(0xFF00FFFF).withValues(alpha: 0.04),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(0, scanY - 20, size.width, 40));

    canvas.drawRect(
      Rect.fromLTWH(0, scanY - 20, size.width, 40),
      scanPaint,
    );

    // Línea brillante central del scan
    final brightLine = Paint()
      ..color = const Color(0xFF00FFFF).withValues(alpha: 0.08)
      ..strokeWidth = 1.0;
    canvas.drawLine(
      Offset(0, scanY),
      Offset(size.width, scanY),
      brightLine,
    );
  }

  @override
  bool shouldRepaint(covariant _ScanlinePainter oldDelegate) {
    return oldDelegate.animationValue != animationValue;
  }
}
