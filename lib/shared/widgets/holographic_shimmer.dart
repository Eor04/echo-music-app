import 'dart:math';
import 'package:flutter/material.dart';

/// Shimmer holográfico diagonal que cruza la portada periódicamente.
/// Crea un efecto de holograma/tarjeta holográfica.
class HolographicShimmer extends StatefulWidget {
  final Widget child;
  final Duration interval;

  const HolographicShimmer({
    super.key,
    required this.child,
    this.interval = const Duration(seconds: 4),
  });

  @override
  State<HolographicShimmer> createState() => _HolographicShimmerState();
}

class _HolographicShimmerState extends State<HolographicShimmer>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _startShimmerCycle();
  }

  void _startShimmerCycle() async {
    while (mounted) {
      await Future.delayed(widget.interval);
      if (mounted) {
        await _controller.forward(from: 0.0);
      }
    }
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
        return ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            children: [
              widget.child,
              if (_controller.isAnimating)
                Positioned.fill(
                  child: CustomPaint(
                    painter: _ShimmerPainter(
                      progress: _controller.value,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _ShimmerPainter extends CustomPainter {
  final double progress;

  _ShimmerPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    // La banda de luz se mueve diagonalmente
    final bandWidth = size.width * 0.35;
    // Posición de la banda: de -bandWidth a size.width + bandWidth
    final totalTravel = size.width + bandWidth * 2;
    final bandCenter = -bandWidth + progress * totalTravel;

    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.transparent,
          const Color(0xFF00FFFF).withValues(alpha: 0.03),
          Colors.white.withValues(alpha: 0.08),
          const Color(0xFF00FFFF).withValues(alpha: 0.06),
          Colors.transparent,
        ],
        stops: const [0.0, 0.3, 0.5, 0.7, 1.0],
      ).createShader(
        Rect.fromLTWH(bandCenter - bandWidth / 2, 0, bandWidth, size.height),
      );

    // Dibujar la banda con rotación diagonal
    canvas.save();
    canvas.rotate(-0.4); // ~23 grados de inclinación
    canvas.drawRect(
      Rect.fromLTWH(bandCenter - bandWidth / 2, -size.height * 0.5, bandWidth, size.height * 2),
      paint,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ShimmerPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
