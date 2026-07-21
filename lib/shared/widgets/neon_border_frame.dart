import 'dart:math';
import 'dart:ui' show PathMetric;
import 'package:flutter/material.dart';

/// Marco con borde neón animado que rodea la portada de la canción.
/// Un segmento luminoso recorre continuamente los 4 lados del rectángulo.
class NeonBorderFrame extends StatefulWidget {
  final Widget child;
  final double borderRadius;
  final double padding;

  const NeonBorderFrame({
    super.key,
    required this.child,
    this.borderRadius = 20.0,
    this.padding = 4.0,
  });

  @override
  State<NeonBorderFrame> createState() => _NeonBorderFrameState();
}

class _NeonBorderFrameState extends State<NeonBorderFrame>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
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
          foregroundPainter: _NeonBorderPainter(
            animationValue: _controller.value,
            borderRadius: widget.borderRadius,
          ),
          child: Padding(
            padding: EdgeInsets.all(widget.padding),
            child: widget.child,
          ),
        );
      },
    );
  }
}

class _NeonBorderPainter extends CustomPainter {
  final double animationValue;
  final double borderRadius;

  _NeonBorderPainter({
    required this.animationValue,
    required this.borderRadius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(borderRadius));

    // Borde base sutil (siempre visible)
    final basePaint = Paint()
      ..color = const Color(0xFF00FFFF).withValues(alpha: 0.25)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    canvas.drawRRect(rrect, basePaint);

    // Glow exterior constante sutil
    final outerGlowPaint = Paint()
      ..color = const Color(0xFF00FFFF).withValues(alpha: 0.08)
      ..strokeWidth = 6.0
      ..style = PaintingStyle.stroke
      ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 8);
    canvas.drawRRect(rrect, outerGlowPaint);

    // Segmento brillante que recorre el borde
    _drawScanningSegment(canvas, size);

    // Esquinas brillantes con pulso
    _drawCornerAccents(canvas, size);
  }

  void _drawScanningSegment(Canvas canvas, Size size) {
    final path = Path();
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(borderRadius));
    path.addRRect(rrect);

    // Segmento luminoso - usar PathMetric para recorrer el borde
    final pathMetrics = path.computeMetrics();
    if (pathMetrics.isEmpty) return;

    final metric = pathMetrics.first;
    final totalLength = metric.length;

    // Primer segmento (principal)
    final segmentLength = totalLength * 0.20; // 20% del perímetro
    final start = (animationValue * totalLength) % totalLength;

    _drawGlowSegment(canvas, metric, totalLength, start, segmentLength, 1.0);

    // Segundo segmento (opuesto, más tenue)
    final start2 = (start + totalLength * 0.5) % totalLength;
    _drawGlowSegment(canvas, metric, totalLength, start2, segmentLength * 0.6, 0.5);
  }

  void _drawGlowSegment(Canvas canvas, PathMetric metric, double totalLength,
      double start, double segmentLength, double intensity) {
    // Dividir el segmento en pequeños trozos para crear gradiente de intensidad
    const int segments = 20;
    final stepLength = segmentLength / segments;

    for (int i = 0; i < segments; i++) {
      final t = i / segments;
      final segStart = (start + stepLength * i) % totalLength;
      final segEnd = (segStart + stepLength) % totalLength;

      // Intensidad gaussiana: más brillante en el centro del segmento
      final gaussianT = (t - 0.5).abs() * 2; // 0 en centro, 1 en bordes
      final opacity = (1.0 - gaussianT * gaussianT) * 0.8 * intensity;

      if (opacity < 0.01) continue;

      Path subPath;
      if (segEnd > segStart) {
        subPath = metric.extractPath(segStart, segEnd);
      } else {
        // Wrap around
        final p1 = metric.extractPath(segStart, totalLength);
        final p2 = metric.extractPath(0, segEnd);
        subPath = Path()..addPath(p1, Offset.zero)..addPath(p2, Offset.zero);
      }

      // Línea brillante
      final paint = Paint()
        ..color = const Color(0xFF00FFFF).withValues(alpha: opacity)
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      canvas.drawPath(subPath, paint);

      // Glow
      final glowPaint = Paint()
        ..color = const Color(0xFF00FFFF).withValues(alpha: opacity * 0.4)
        ..strokeWidth = 8.0
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
      canvas.drawPath(subPath, glowPaint);
    }
  }

  void _drawCornerAccents(Canvas canvas, Size size) {
    final corners = [
      Offset(borderRadius, borderRadius),
      Offset(size.width - borderRadius, borderRadius),
      Offset(size.width - borderRadius, size.height - borderRadius),
      Offset(borderRadius, size.height - borderRadius),
    ];

    for (int i = 0; i < corners.length; i++) {
      final phase = i * 0.25;
      final pulse = (sin((animationValue + phase) * 2 * pi) + 1) / 2;
      final opacity = 0.15 + pulse * 0.35;

      final paint = Paint()
        ..color = const Color(0xFF00FFFF).withValues(alpha: opacity)
        ..style = PaintingStyle.fill
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

      canvas.drawCircle(corners[i], 3 + pulse * 2, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _NeonBorderPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue;
  }
}
