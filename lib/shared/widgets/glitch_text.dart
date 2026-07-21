import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

/// Texto con efecto glitch cyberpunk.
/// Cada ~4-6 segundos el texto "glitchea" con desplazamiento horizontal
/// y split de color RGB durante ~150ms.
class GlitchText extends StatefulWidget {
  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;
  final Duration glitchInterval;

  const GlitchText({
    super.key,
    required this.text,
    this.style,
    this.textAlign,
    this.glitchInterval = const Duration(seconds: 5),
  });

  @override
  State<GlitchText> createState() => _GlitchTextState();
}

class _GlitchTextState extends State<GlitchText>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  Timer? _glitchTimer;
  final _random = Random();
  bool _isGlitching = false;
  double _offsetX = 0;
  double _offsetX2 = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() => _isGlitching = false);
      }
    });
    _scheduleNextGlitch();
  }

  void _scheduleNextGlitch() {
    final delay = widget.glitchInterval +
        Duration(milliseconds: _random.nextInt(2000) - 1000);
    _glitchTimer = Timer(delay, () {
      if (mounted) {
        _triggerGlitch();
        _scheduleNextGlitch();
      }
    });
  }

  void _triggerGlitch() {
    setState(() {
      _isGlitching = true;
      _offsetX = (_random.nextDouble() - 0.5) * 8;
      _offsetX2 = (_random.nextDouble() - 0.5) * 6;
    });
    _controller.forward(from: 0.0);
  }

  @override
  void dispose() {
    _glitchTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final baseStyle = widget.style ?? const TextStyle(color: Colors.white);

    if (!_isGlitching) {
      return Text(
        widget.text,
        style: baseStyle,
        textAlign: widget.textAlign,
      );
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final progress = _controller.value;
        // Intensidad del glitch: fuerte al inicio, se desvanece
        final intensity = (1.0 - progress);

        return Stack(
          children: [
            // Capa roja desplazada
            Transform.translate(
              offset: Offset(_offsetX * intensity, 0),
              child: Text(
                widget.text,
                style: baseStyle.copyWith(
                  color: const Color(0xFFFF0040).withValues(alpha: 0.7 * intensity),
                ),
                textAlign: widget.textAlign,
              ),
            ),
            // Capa azul desplazada (dirección opuesta)
            Transform.translate(
              offset: Offset(_offsetX2 * intensity, 0),
              child: Text(
                widget.text,
                style: baseStyle.copyWith(
                  color: const Color(0xFF00FFFF).withValues(alpha: 0.7 * intensity),
                ),
                textAlign: widget.textAlign,
              ),
            ),
            // Texto principal
            Text(
              widget.text,
              style: baseStyle,
              textAlign: widget.textAlign,
            ),
          ],
        );
      },
    );
  }
}
