import 'dart:math';
import 'package:flutter/material.dart';

/// Partículas neón flotantes con movimiento browniano.
/// Se intensifican cuando isPlaying es true.
class NeonParticles extends StatefulWidget {
  final bool isPlaying;
  final int particleCount;

  const NeonParticles({
    super.key,
    this.isPlaying = false,
    this.particleCount = 30,
  });

  @override
  State<NeonParticles> createState() => _NeonParticlesState();
}

class _NeonParticlesState extends State<NeonParticles>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late List<_Particle> _particles;
  final _random = Random(DateTime.now().millisecondsSinceEpoch);

  @override
  void initState() {
    super.initState();
    _particles = List.generate(widget.particleCount, (_) => _Particle(_random));
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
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
          painter: _ParticlesPainter(
            particles: _particles,
            isPlaying: widget.isPlaying,
            time: _controller.value,
          ),
          size: Size.infinite,
        );
      },
    );
  }
}

class _Particle {
  double x; // 0.0 - 1.0 normalized
  double y;
  double vx;
  double vy;
  double size;
  double phase;
  double speed;

  _Particle(Random random)
      : x = random.nextDouble(),
        y = random.nextDouble(),
        vx = (random.nextDouble() - 0.5) * 0.002,
        vy = (random.nextDouble() - 0.5) * 0.002,
        size = 1.0 + random.nextDouble() * 2.0,
        phase = random.nextDouble() * 2 * pi,
        speed = 0.5 + random.nextDouble();
}

class _ParticlesPainter extends CustomPainter {
  final List<_Particle> particles;
  final bool isPlaying;
  final double time;

  _ParticlesPainter({
    required this.particles,
    required this.isPlaying,
    required this.time,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final speedMultiplier = isPlaying ? 2.0 : 1.0;
    final brightnessMultiplier = isPlaying ? 1.5 : 1.0;

    for (final p in particles) {
      // Actualizar posición con movimiento browniano
      p.x += p.vx * speedMultiplier + sin(time * 2 * pi + p.phase) * 0.0005 * p.speed;
      p.y += p.vy * speedMultiplier + cos(time * 2 * pi + p.phase * 1.3) * 0.0003 * p.speed;

      // Wrap around
      if (p.x < 0) p.x = 1.0;
      if (p.x > 1) p.x = 0.0;
      if (p.y < 0) p.y = 1.0;
      if (p.y > 1) p.y = 0.0;

      final px = p.x * size.width;
      final py = p.y * size.height;

      // Parpadeo suave
      final flicker = (sin(time * 2 * pi * 3 + p.phase) + 1) / 2;
      final alpha = (0.2 + flicker * 0.5) * brightnessMultiplier;

      // Partícula principal
      final paint = Paint()
        ..color = const Color(0xFF00FFFF).withValues(alpha: alpha.clamp(0.0, 1.0))
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(px, py), p.size, paint);

      // Glow
      if (alpha > 0.3) {
        final glowPaint = Paint()
          ..color = const Color(0xFF00FFFF).withValues(alpha: (alpha * 0.3).clamp(0.0, 1.0))
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
        canvas.drawCircle(Offset(px, py), p.size * 2.5, glowPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ParticlesPainter oldDelegate) => true;
}
