import 'package:flutter/material.dart';

/// Botón Play/Pausa con micro-animaciones de pulso y onda neón.
/// Al presionar, el botón escala momentáneamente y emite un ripple cyan.
class AnimatedPlayButton extends StatefulWidget {
  final bool isPlaying;
  final VoidCallback onPressed;
  final double size;

  const AnimatedPlayButton({
    super.key,
    required this.isPlaying,
    required this.onPressed,
    this.size = 72,
  });

  @override
  State<AnimatedPlayButton> createState() => _AnimatedPlayButtonState();
}

class _AnimatedPlayButtonState extends State<AnimatedPlayButton>
    with TickerProviderStateMixin {
  late AnimationController _scaleController;
  late AnimationController _rippleController;
  late AnimationController _glowController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rippleAnimation;

  @override
  void initState() {
    super.initState();

    // Animación de escala al tocar
    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.2), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.2, end: 1.0), weight: 50),
    ]).animate(CurvedAnimation(parent: _scaleController, curve: Curves.easeInOut));

    // Animación de ripple neón
    _rippleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _rippleAnimation = Tween<double>(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _rippleController, curve: Curves.easeOut));

    // Glow pulsante continuo cuando está reproduciendo
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    if (widget.isPlaying) {
      _glowController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant AnimatedPlayButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying != oldWidget.isPlaying) {
      if (widget.isPlaying) {
        _glowController.repeat(reverse: true);
      } else {
        _glowController.animateTo(0.0, duration: const Duration(milliseconds: 400));
      }
    }
  }

  @override
  void dispose() {
    _scaleController.dispose();
    _rippleController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  void _handleTap() {
    _scaleController.forward(from: 0.0);
    _rippleController.forward(from: 0.0);
    widget.onPressed();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_scaleAnimation, _rippleAnimation, _glowController]),
      builder: (context, child) {
        final glowIntensity = widget.isPlaying ? (0.2 + _glowController.value * 0.3) : 0.1;
        final rippleProgress = _rippleAnimation.value;
        final rippleOpacity = (1.0 - rippleProgress) * 0.4;

        return SizedBox(
          width: widget.size + 40,
          height: widget.size + 40,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Ripple neón expandible
              if (rippleProgress > 0 && rippleProgress < 1)
                Container(
                  width: (widget.size + 20) * (1 + rippleProgress * 0.5),
                  height: (widget.size + 20) * (1 + rippleProgress * 0.5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFF00FFFF).withValues(alpha: rippleOpacity),
                      width: 2.0 * (1 - rippleProgress),
                    ),
                  ),
                ),

              // Glow exterior
              Container(
                width: widget.size + 16,
                height: widget.size + 16,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF00FFFF).withValues(alpha: glowIntensity),
                      blurRadius: 30 + _glowController.value * 15,
                      spreadRadius: 2 + _glowController.value * 5,
                    ),
                  ],
                ),
              ),

              // Botón principal con escala
              Transform.scale(
                scale: _scaleAnimation.value,
                child: GestureDetector(
                  onTap: _handleTap,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    transitionBuilder: (child, animation) {
                      return ScaleTransition(
                        scale: animation,
                        child: FadeTransition(opacity: animation, child: child),
                      );
                    },
                    child: Icon(
                      widget.isPlaying ? Icons.pause_circle_filled : Icons.play_circle_filled,
                      key: ValueKey(widget.isPlaying),
                      color: const Color(0xFF00FFFF),
                      size: widget.size,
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
