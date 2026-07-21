import 'dart:math';
import 'package:flutter/material.dart';

/// Botón "Me Gusta" con explosión de partículas cyan al activar.
/// Al dar like: pulso de escala + partículas disparadas en 8 direcciones.
/// Al quitar like: fade out suave.
class AnimatedLikeButton extends StatefulWidget {
  final bool isLiked;
  final VoidCallback onPressed;

  const AnimatedLikeButton({
    super.key,
    required this.isLiked,
    required this.onPressed,
  });

  @override
  State<AnimatedLikeButton> createState() => _AnimatedLikeButtonState();
}

class _AnimatedLikeButtonState extends State<AnimatedLikeButton>
    with TickerProviderStateMixin {
  late AnimationController _scaleController;
  late AnimationController _particleController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.7), weight: 15),
      TweenSequenceItem(tween: Tween(begin: 0.7, end: 1.4), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 1.4, end: 1.0), weight: 45),
    ]).animate(CurvedAnimation(parent: _scaleController, curve: Curves.easeInOut));

    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
  }

  @override
  void didUpdateWidget(covariant AnimatedLikeButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isLiked && !oldWidget.isLiked) {
      // Se activó el like → animación completa
      _scaleController.forward(from: 0.0);
      _particleController.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _scaleController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_scaleAnimation, _particleController]),
      builder: (context, child) {
        return SizedBox(
          width: 60,
          height: 60,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Partículas explosivas
              if (_particleController.isAnimating || _particleController.value > 0)
                CustomPaint(
                  painter: _ParticlePainter(
                    progress: _particleController.value,
                  ),
                  size: const Size(60, 60),
                ),

              // Flash circular al activar
              if (_particleController.isAnimating && _particleController.value < 0.3)
                Container(
                  width: 36 + _particleController.value * 20,
                  height: 36 + _particleController.value * 20,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF00FFFF).withValues(alpha: 
                      (0.3 - _particleController.value) * 1.0,
                    ),
                  ),
                ),

              // Ícono principal con escala
              Transform.scale(
                scale: _scaleAnimation.value,
                child: GestureDetector(
                  onTap: widget.onPressed,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    transitionBuilder: (child, animation) {
                      return FadeTransition(opacity: animation, child: child);
                    },
                    child: Icon(
                      widget.isLiked ? Icons.thumb_up : Icons.thumb_up_outlined,
                      key: ValueKey(widget.isLiked),
                      color: widget.isLiked
                          ? const Color(0xFF00FFFF)
                          : Colors.white54,
                      size: 28,
                      shadows: widget.isLiked
                          ? [
                              const Shadow(
                                color: Color(0xFF00FFFF),
                                blurRadius: 12,
                              ),
                            ]
                          : null,
                    ),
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

class _ParticlePainter extends CustomPainter {
  final double progress;

  _ParticlePainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;

    final center = Offset(size.width / 2, size.height / 2);
    const int particleCount = 8;
    final random = Random(42);

    for (int i = 0; i < particleCount; i++) {
      final angle = (i / particleCount) * 2 * pi + (random.nextDouble() * 0.5);
      final distance = 8 + progress * 22 + random.nextDouble() * 8;
      final opacity = (1.0 - progress).clamp(0.0, 1.0);
      final particleSize = (3.0 - progress * 2.5).clamp(0.5, 3.0);

      final x = center.dx + cos(angle) * distance;
      final y = center.dy + sin(angle) * distance;

      final paint = Paint()
        ..color = const Color(0xFF00FFFF).withValues(alpha: opacity * 0.8)
        ..style = PaintingStyle.fill;

      canvas.drawCircle(Offset(x, y), particleSize, paint);

      // Glow de partícula
      final glowPaint = Paint()
        ..color = const Color(0xFF00FFFF).withValues(alpha: opacity * 0.3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
      canvas.drawCircle(Offset(x, y), particleSize * 2, glowPaint);
    }

    // Anillo expansivo
    if (progress < 0.5) {
      final ringOpacity = (0.5 - progress) * 0.6;
      final ringRadius = 12 + progress * 30;
      final ringPaint = Paint()
        ..color = const Color(0xFF00FFFF).withValues(alpha: ringOpacity)
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke;
      canvas.drawCircle(center, ringRadius, ringPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ParticlePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
