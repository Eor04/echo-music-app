import 'package:flutter/material.dart';

/// Transición de página cyberpunk con efecto de escaneo horizontal neón.
/// Una línea neón barre la pantalla mientras la nueva página aparece.
class CyberpunkPageRoute<T> extends PageRouteBuilder<T> {
  final Widget page;

  CyberpunkPageRoute({required this.page})
      : super(
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionDuration: const Duration(milliseconds: 500),
          reverseTransitionDuration: const Duration(milliseconds: 400),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return Stack(
              children: [
                // Página que se va (fade out)
                FadeTransition(
                  opacity: Tween<double>(begin: 1.0, end: 0.0)
                      .animate(CurvedAnimation(
                    parent: animation,
                    curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
                  )),
                  child: const SizedBox.expand(), // Placeholder for old page
                ),

                // Nueva página (fade in con slide)
                SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0.0, 0.03),
                    end: Offset.zero,
                  ).animate(CurvedAnimation(
                    parent: animation,
                    curve: const Interval(0.3, 1.0, curve: Curves.easeOut),
                  )),
                  child: FadeTransition(
                    opacity: Tween<double>(begin: 0.0, end: 1.0)
                        .animate(CurvedAnimation(
                      parent: animation,
                      curve: const Interval(0.2, 0.8, curve: Curves.easeOut),
                    )),
                    child: child,
                  ),
                ),

                // Línea de escaneo neón
                AnimatedBuilder(
                  animation: animation,
                  builder: (context, _) {
                    if (animation.value <= 0 || animation.value >= 1) {
                      return const SizedBox.shrink();
                    }
                    final screenWidth = MediaQuery.of(context).size.width;
                    final lineX = animation.value * screenWidth;
                    final opacity = animation.value < 0.5
                        ? animation.value * 2
                        : (1.0 - animation.value) * 2;

                    return Positioned(
                      left: lineX - 2,
                      top: 0,
                      bottom: 0,
                      child: Container(
                        width: 4,
                        decoration: BoxDecoration(
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF00FFFF)
                                  .withValues(alpha: opacity * 0.5),
                              blurRadius: 20,
                              spreadRadius: 10,
                            ),
                          ],
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              const Color(0xFF00FFFF).withValues(alpha: 0),
                              const Color(0xFF00FFFF)
                                  .withValues(alpha: opacity * 0.8),
                              const Color(0xFF00FFFF)
                                  .withValues(alpha: opacity),
                              const Color(0xFF00FFFF)
                                  .withValues(alpha: opacity * 0.8),
                              const Color(0xFF00FFFF).withValues(alpha: 0),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            );
          },
        );
}
