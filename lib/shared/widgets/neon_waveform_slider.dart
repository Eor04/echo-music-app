import 'dart:math';
import 'package:flutter/material.dart';

/// Slider con forma de onda sinusoidal como track.
/// La parte activa es cyan brillante con glow, la inactiva es tenue.
class NeonWaveformSlider extends StatefulWidget {
  final double value;
  final double max;
  final bool isPlaying;
  final ValueChanged<double> onChanged;

  const NeonWaveformSlider({
    super.key,
    required this.value,
    required this.max,
    required this.isPlaying,
    required this.onChanged,
  });

  @override
  State<NeonWaveformSlider> createState() => _NeonWaveformSliderState();
}

class _NeonWaveformSliderState extends State<NeonWaveformSlider>
    with SingleTickerProviderStateMixin {
  late AnimationController _waveController;

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );
    if (widget.isPlaying) {
      _waveController.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant NeonWaveformSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying && !oldWidget.isPlaying) {
      _waveController.repeat();
    } else if (!widget.isPlaying && oldWidget.isPlaying) {
      _waveController.animateTo(1.0, duration: const Duration(milliseconds: 500))
          .then((_) {
        if (!widget.isPlaying && mounted) {
          _waveController.stop();
        }
      });
    }
  }

  @override
  void dispose() {
    _waveController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _waveController,
      builder: (context, child) {
        return GestureDetector(
          onHorizontalDragUpdate: (details) {
            final box = context.findRenderObject() as RenderBox;
            final localX = details.localPosition.dx;
            final fraction = (localX / box.size.width).clamp(0.0, 1.0);
            widget.onChanged(fraction * widget.max);
          },
          onTapDown: (details) {
            final box = context.findRenderObject() as RenderBox;
            final localX = details.localPosition.dx;
            final fraction = (localX / box.size.width).clamp(0.0, 1.0);
            widget.onChanged(fraction * widget.max);
          },
          child: SizedBox(
            height: 40,
            child: CustomPaint(
              painter: _WaveformPainter(
                progress: widget.max > 0 ? (widget.value / widget.max).clamp(0.0, 1.0) : 0.0,
                wavePhase: _waveController.value,
                isPlaying: widget.isPlaying,
              ),
              size: Size.infinite,
            ),
          ),
        );
      },
    );
  }
}

class _WaveformPainter extends CustomPainter {
  final double progress;
  final double wavePhase;
  final bool isPlaying;

  _WaveformPainter({
    required this.progress,
    required this.wavePhase,
    required this.isPlaying,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final centerY = size.height / 2;
    final amplitude = isPlaying ? 8.0 : 4.0;
    final progressX = progress * size.width;

    // Generar puntos de la onda
    final random = Random(42);
    final activePath = Path();
    final inactivePath = Path();

    activePath.moveTo(0, centerY);
    inactivePath.moveTo(progressX, centerY);

    for (double x = 0; x <= size.width; x += 1.5) {
      // Múltiples ondas superpuestas para apariencia orgánica
      final pseudoRandom = random.nextDouble() * 0.3;
      final wave1 = sin(x * 0.05 + wavePhase * 2 * pi) * amplitude;
      final wave2 = sin(x * 0.08 + wavePhase * 2 * pi * 1.3 + 1.5) * amplitude * 0.4;
      final wave3 = sin(x * 0.15 + wavePhase * 2 * pi * 0.7 + 3.0) * amplitude * 0.2;
      final y = centerY + wave1 + wave2 + wave3 + pseudoRandom;

      if (x <= progressX) {
        activePath.lineTo(x, y);
      } else {
        if (x == progressX || (x - 1.5 < progressX && x > progressX)) {
          inactivePath.moveTo(x, y);
        }
        inactivePath.lineTo(x, y);
      }
    }

    // Dibujar parte inactiva
    final inactivePaint = Paint()
      ..color = const Color(0xFF00FFFF).withValues(alpha: 0.15)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(inactivePath, inactivePaint);

    // Dibujar parte activa con glow
    final activeGlowPaint = Paint()
      ..color = const Color(0xFF00FFFF).withValues(alpha: 0.25)
      ..strokeWidth = 6.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawPath(activePath, activeGlowPaint);

    final activePaint = Paint()
      ..color = const Color(0xFF00FFFF)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(activePath, activePaint);

    // Thumb (punto en la posición actual)
    if (progress > 0) {
      // Calcular Y en la posición del progress
      final thumbWave1 = sin(progressX * 0.05 + wavePhase * 2 * pi) * amplitude;
      final thumbWave2 = sin(progressX * 0.08 + wavePhase * 2 * pi * 1.3 + 1.5) * amplitude * 0.4;
      final thumbY = centerY + thumbWave1 + thumbWave2;

      // Glow del thumb
      final thumbGlow = Paint()
        ..color = const Color(0xFF00FFFF).withValues(alpha: 0.3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
      canvas.drawCircle(Offset(progressX, thumbY), 8, thumbGlow);

      // Thumb principal
      final thumbPaint = Paint()
        ..color = const Color(0xFF00FFFF)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(progressX, thumbY), 5, thumbPaint);

      // Centro del thumb
      final thumbCenter = Paint()
        ..color = const Color(0xFF050508)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(progressX, thumbY), 2, thumbCenter);
    }
  }

  @override
  bool shouldRepaint(covariant _WaveformPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.wavePhase != wavePhase ||
        oldDelegate.isPlaying != isPlaying;
  }
}
