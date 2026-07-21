import 'package:flutter/material.dart';

/// Snackbar cyberpunk con borde neón, fondo glassmorphism y flash de entrada.
void showNeonSnackBar(BuildContext context, String message, {IconData icon = Icons.check_circle_outline}) {
  ScaffoldMessenger.of(context).clearSnackBars();
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: _NeonSnackBarContent(message: message, icon: icon),
      backgroundColor: Colors.transparent,
      elevation: 0,
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      padding: EdgeInsets.zero,
      duration: const Duration(seconds: 3),
    ),
  );
}

class _NeonSnackBarContent extends StatefulWidget {
  final String message;
  final IconData icon;

  const _NeonSnackBarContent({required this.message, required this.icon});

  @override
  State<_NeonSnackBarContent> createState() => _NeonSnackBarContentState();
}

class _NeonSnackBarContentState extends State<_NeonSnackBarContent>
    with SingleTickerProviderStateMixin {
  late AnimationController _flashController;

  @override
  void initState() {
    super.initState();
    _flashController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    )..forward();
  }

  @override
  void dispose() {
    _flashController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _flashController,
      builder: (context, child) {
        final flash = 1.0 - _flashController.value;

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: const Color(0xFF0A0A10).withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Color.lerp(
                const Color(0xFF00FFFF).withValues(alpha: 0.8),
                const Color(0xFF00FFFF).withValues(alpha: 0.3),
                _flashController.value,
              )!,
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF00FFFF).withValues(alpha: 0.1 + flash * 0.3),
                blurRadius: 12 + flash * 20,
                spreadRadius: flash * 4,
              ),
            ],
          ),
          child: Row(
            children: [
              Icon(
                widget.icon,
                color: const Color(0xFF00FFFF),
                size: 22,
                shadows: const [
                  Shadow(color: Color(0xFF00FFFF), blurRadius: 8),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  widget.message,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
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
