import 'dart:math';
import 'package:flutter/material.dart';

/// Spinner de carga cyberpunk: hexágono rotando con bordes neón y glow.
class CyberpunkSpinner extends StatefulWidget {
  final double size;
  const CyberpunkSpinner({super.key, this.size = 48});

  @override
  State<CyberpunkSpinner> createState() => _CyberpunkSpinnerState();
}

class _CyberpunkSpinnerState extends State<CyberpunkSpinner>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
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
        return Transform.rotate(
          angle: _controller.value * 2 * pi,
          child: CustomPaint(
            painter: _HexagonPainter(
              animationValue: _controller.value,
            ),
            size: Size(widget.size, widget.size),
          ),
        );
      },
    );
  }
}

class _HexagonPainter extends CustomPainter {
  final double animationValue;

  _HexagonPainter({required this.animationValue});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 4;

    // Crear path del hexágono
    final path = Path();
    for (int i = 0; i < 6; i++) {
      final angle = (i * 60 - 90) * pi / 180;
      final x = center.dx + radius * cos(angle);
      final y = center.dy + radius * sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();

    // Glow exterior pulsante
    final pulse = (sin(animationValue * 2 * pi) + 1) / 2;
    final glowPaint = Paint()
      ..color = const Color(0xFF00FFFF).withValues(alpha: 0.1 + pulse * 0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawPath(path, glowPaint);

    // Borde del hexágono
    final borderPaint = Paint()
      ..color = const Color(0xFF00FFFF).withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, borderPaint);

    // Segmento brillante que recorre los lados
    final metrics = path.computeMetrics();
    if (metrics.isNotEmpty) {
      final metric = metrics.first;
      final totalLength = metric.length;
      final segmentLength = totalLength * 0.3;
      final start = (animationValue * totalLength) % totalLength;

      Path segmentPath;
      final end = start + segmentLength;
      if (end <= totalLength) {
        segmentPath = metric.extractPath(start, end);
      } else {
        final p1 = metric.extractPath(start, totalLength);
        final p2 = metric.extractPath(0, end - totalLength);
        segmentPath = Path()..addPath(p1, Offset.zero)..addPath(p2, Offset.zero);
      }

      final brightPaint = Paint()
        ..color = const Color(0xFF00FFFF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round;
      canvas.drawPath(segmentPath, brightPaint);

      final brightGlow = Paint()
        ..color = const Color(0xFF00FFFF).withValues(alpha: 0.5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
      canvas.drawPath(segmentPath, brightGlow);
    }

    // Punto central pulsante
    final dotPaint = Paint()
      ..color = const Color(0xFF00FFFF).withValues(alpha: 0.3 + pulse * 0.4)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 2 + pulse * 1.5, dotPaint);
  }

  @override
  bool shouldRepaint(covariant _HexagonPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue;
  }
}
