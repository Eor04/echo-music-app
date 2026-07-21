import 'dart:math';
import 'package:flutter/material.dart';

/// Barras de ecualizador animadas que reaccionan al estado de reproducción.
/// Las barras saltan hacia arriba cuando isPlaying es true, y se desinflan al pausar.
class NeonEqualizer extends StatefulWidget {
  final bool isPlaying;
  final int barCount;
  final double height;
  final double barWidth;

  const NeonEqualizer({
    super.key,
    required this.isPlaying,
    this.barCount = 32,
    this.height = 120,
    this.barWidth = 3.0,
  });

  @override
  State<NeonEqualizer> createState() => _NeonEqualizerState();
}

class _NeonEqualizerState extends State<NeonEqualizer>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
    if (widget.isPlaying) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant NeonEqualizer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying && !oldWidget.isPlaying) {
      _controller.repeat();
    } else if (!widget.isPlaying && oldWidget.isPlaying) {
      // No parar bruscamente, dejar que termine el ciclo actual
      _controller.animateTo(1.0, duration: const Duration(milliseconds: 600))
          .then((_) {
        if (!widget.isPlaying && mounted) {
          _controller.stop();
        }
      });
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
        return CustomPaint(
          painter: _EqualizerPainter(
            animationValue: _controller.value,
            isPlaying: widget.isPlaying,
            barCount: widget.barCount,
            barWidth: widget.barWidth,
          ),
          size: Size(double.infinity, widget.height),
        );
      },
    );
  }
}

class _EqualizerPainter extends CustomPainter {
  final double animationValue;
  final bool isPlaying;
  final int barCount;
  final double barWidth;

  _EqualizerPainter({
    required this.animationValue,
    required this.isPlaying,
    required this.barCount,
    required this.barWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final totalSpacing = size.width / barCount;
    final random = Random(42);

    for (int i = 0; i < barCount; i++) {
      // Cada barra tiene una fase y amplitud diferente para simular frecuencias
      final phase = random.nextDouble() * 2 * pi;
      final baseAmplitude = 0.3 + random.nextDouble() * 0.7;
      final frequency = 1.0 + random.nextDouble() * 2.0;

      double heightFraction;
      if (isPlaying) {
        // Ondulación sinusoidal con múltiples armónicos
        final wave1 = sin(animationValue * 2 * pi * frequency + phase);
        final wave2 = sin(animationValue * 2 * pi * frequency * 1.5 + phase * 0.7) * 0.3;
        final wave3 = sin(animationValue * 2 * pi * frequency * 2.3 + phase * 1.3) * 0.15;
        heightFraction = ((wave1 + wave2 + wave3 + 1.45) / 2.9) * baseAmplitude;
        heightFraction = heightFraction.clamp(0.05, 1.0);
      } else {
        // Al pausar, las barras bajan suavemente a un mínimo
        heightFraction = 0.05;
      }

      final barHeight = size.height * heightFraction;
      final x = i * totalSpacing + (totalSpacing - barWidth) / 2;
      final y = size.height - barHeight;

      // Gradiente para cada barra
      final rect = Rect.fromLTWH(x, y, barWidth, barHeight);
      final gradient = LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        colors: [
          const Color(0xFF00FFFF).withValues(alpha: 0.6),
          const Color(0xFF00BFFF).withValues(alpha: 0.9),
          const Color(0xFF00FFFF),
        ],
      );

      final paint = Paint()
        ..shader = gradient.createShader(rect)
        ..style = PaintingStyle.fill;

      // Barra principal
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(1.5)),
        paint,
      );

      // Glow suave
      if (heightFraction > 0.3) {
        final glowPaint = Paint()
          ..color = const Color(0xFF00FFFF).withValues(alpha: heightFraction * 0.15)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x - 1, y, barWidth + 2, barHeight),
            const Radius.circular(2),
          ),
          glowPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _EqualizerPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue ||
        oldDelegate.isPlaying != isPlaying;
  }
}

/// Mini versión del ecualizador para usar en el MiniPlayer
class MiniNeonEqualizer extends StatefulWidget {
  final bool isPlaying;

  const MiniNeonEqualizer({super.key, required this.isPlaying});

  @override
  State<MiniNeonEqualizer> createState() => _MiniNeonEqualizerState();
}

class _MiniNeonEqualizerState extends State<MiniNeonEqualizer>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    if (widget.isPlaying) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant MiniNeonEqualizer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying && !oldWidget.isPlaying) {
      _controller.repeat();
    } else if (!widget.isPlaying && oldWidget.isPlaying) {
      _controller.animateTo(1.0, duration: const Duration(milliseconds: 400))
          .then((_) {
        if (!widget.isPlaying && mounted) {
          _controller.stop();
        }
      });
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
        return SizedBox(
          width: 20,
          height: 16,
          child: CustomPaint(
            painter: _MiniEqualizerPainter(
              animationValue: _controller.value,
              isPlaying: widget.isPlaying,
            ),
          ),
        );
      },
    );
  }
}

class _MiniEqualizerPainter extends CustomPainter {
  final double animationValue;
  final bool isPlaying;

  _MiniEqualizerPainter({required this.animationValue, required this.isPlaying});

  @override
  void paint(Canvas canvas, Size size) {
    const int barCount = 4;
    final barWidth = size.width / (barCount * 2 - 1);
    final paint = Paint()
      ..color = const Color(0xFF00FFFF)
      ..style = PaintingStyle.fill;

    final phases = [0.0, 1.2, 0.6, 1.8];

    for (int i = 0; i < barCount; i++) {
      double heightFraction;
      if (isPlaying) {
        heightFraction = (sin(animationValue * 2 * pi + phases[i]) + 1) / 2;
        heightFraction = 0.2 + heightFraction * 0.8;
      } else {
        heightFraction = 0.15;
      }

      final barHeight = size.height * heightFraction;
      final x = i * barWidth * 2;
      final y = size.height - barHeight;

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y, barWidth, barHeight),
          const Radius.circular(1),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _MiniEqualizerPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue ||
        oldDelegate.isPlaying != isPlaying;
  }
}
