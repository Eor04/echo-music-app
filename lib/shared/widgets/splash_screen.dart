import 'dart:math';
import 'package:flutter/material.dart';
import 'neon_background.dart';
import 'neon_particles.dart';

/// Splash screen con animación de circuito eléctrico y logo neón.
class SplashScreen extends StatefulWidget {
  final Widget nextScreen;

  const SplashScreen({super.key, required this.nextScreen});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _circuitController;
  late AnimationController _logoController;
  late AnimationController _flashController;
  late Animation<double> _logoScale;
  late Animation<double> _logoOpacity;

  @override
  void initState() {
    super.initState();

    // Fase 1: Circuito se traza (0-1.5s)
    _circuitController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    // Fase 2: Logo aparece (1.0-2.0s)
    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _logoScale = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.elasticOut),
    );
    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: const Interval(0.0, 0.5)),
    );

    // Fase 3: Flash neón (2.0-2.3s)
    _flashController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _startAnimation();
  }

  void _startAnimation() async {
    await Future.delayed(const Duration(milliseconds: 200));
    if (!mounted) return;
    _circuitController.forward();

    await Future.delayed(const Duration(milliseconds: 1000));
    if (!mounted) return;
    _logoController.forward();

    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    _flashController.forward();

    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;

    // Navegar al main screen
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => widget.nextScreen,
        transitionDuration: const Duration(milliseconds: 600),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  @override
  void dispose() {
    _circuitController.dispose();
    _logoController.dispose();
    _flashController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF050508),
      body: NeonBackground(
        child: Stack(
          children: [
            // Partículas
            const Positioned.fill(
              child: NeonParticles(isPlaying: false, particleCount: 20),
            ),

            // Circuito trazándose
            Center(
              child: AnimatedBuilder(
                animation: _circuitController,
                builder: (context, child) {
                  return CustomPaint(
                    painter: _CircuitPainter(
                      progress: _circuitController.value,
                    ),
                    size: const Size(250, 250),
                  );
                },
              ),
            ),

            // Logo
            Center(
              child: AnimatedBuilder(
                animation: Listenable.merge([_logoController, _flashController]),
                builder: (context, child) {
                  return Opacity(
                    opacity: _logoOpacity.value,
                    child: Transform.scale(
                      scale: _logoScale.value,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Icono
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: const Color(0xFF00FFFF).withValues(alpha: 0.6),
                                width: 2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF00FFFF).withValues(
                                    alpha: 0.2 + _flashController.value * 0.5,
                                  ),
                                  blurRadius: 20 + _flashController.value * 30,
                                  spreadRadius: _flashController.value * 10,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.headphones,
                              color: Color(0xFF00FFFF),
                              size: 48,
                              shadows: [Shadow(color: Color(0xFF00FFFF), blurRadius: 15)],
                            ),
                          ),
                          const SizedBox(height: 24),
                          // Texto
                          Text(
                            'ECHO',
                            style: TextStyle(
                              color: const Color(0xFF00FFFF),
                              fontSize: 42,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 12,
                              shadows: [
                                Shadow(
                                  color: const Color(0xFF00FFFF).withValues(
                                    alpha: 0.5 + _flashController.value * 0.5,
                                  ),
                                  blurRadius: 15 + _flashController.value * 25,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'MUSIC',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.7),
                              fontSize: 16,
                              fontWeight: FontWeight.w300,
                              letterSpacing: 8,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            // Flash overlay
            AnimatedBuilder(
              animation: _flashController,
              builder: (context, child) {
                if (_flashController.value <= 0) return const SizedBox.shrink();
                final flash = (1.0 - _flashController.value);
                return Container(
                  color: const Color(0xFF00FFFF).withValues(alpha: flash * 0.15),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _CircuitPainter extends CustomPainter {
  final double progress;

  _CircuitPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.4;

    // Dibujar circuito circular con segmentos
    final path = Path();
    final totalAngle = 2 * pi * progress;

    for (double angle = 0; angle < totalAngle; angle += 0.05) {
      final r = radius + sin(angle * 6) * 8;
      final x = center.dx + r * cos(angle - pi / 2);
      final y = center.dy + r * sin(angle - pi / 2);

      if (angle == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    // Glow del circuito
    final glowPaint = Paint()
      ..color = const Color(0xFF00FFFF).withValues(alpha: 0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawPath(path, glowPaint);

    // Circuito principal
    final paint = Paint()
      ..color = const Color(0xFF00FFFF).withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(path, paint);

    // Punto luminoso en la punta
    if (progress > 0) {
      final tipAngle = totalAngle - pi / 2;
      final tipR = radius + sin(totalAngle * 6) * 8;
      final tipX = center.dx + tipR * cos(tipAngle);
      final tipY = center.dy + tipR * sin(tipAngle);

      final tipGlow = Paint()
        ..color = const Color(0xFF00FFFF).withValues(alpha: 0.8)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
      canvas.drawCircle(Offset(tipX, tipY), 4, tipGlow);

      final tipPaint = Paint()
        ..color = const Color(0xFF00FFFF)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(tipX, tipY), 2, tipPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _CircuitPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
