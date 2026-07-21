import 'dart:async';
import 'package:flutter/material.dart';

/// Barra de búsqueda cyberpunk con borde neón, cursor cyan,
/// y placeholder con efecto typewriter.
class CyberpunkSearchBar extends StatefulWidget {
  final TextEditingController controller;
  final ValueChanged<String> onSubmitted;
  final String placeholderText;

  const CyberpunkSearchBar({
    super.key,
    required this.controller,
    required this.onSubmitted,
    this.placeholderText = 'Buscar canciones, artistas...',
  });

  @override
  State<CyberpunkSearchBar> createState() => _CyberpunkSearchBarState();
}

class _CyberpunkSearchBarState extends State<CyberpunkSearchBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _borderController;
  final FocusNode _focusNode = FocusNode();
  bool _isFocused = false;
  String _typedPlaceholder = '';
  Timer? _typewriterTimer;
  int _charIndex = 0;
  bool _showCursor = true;
  Timer? _cursorTimer;

  @override
  void initState() {
    super.initState();
    _borderController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
    _focusNode.addListener(() {
      setState(() => _isFocused = _focusNode.hasFocus);
    });
    _startTypewriter();
    _startCursorBlink();
  }

  void _startTypewriter() {
    _typewriterTimer = Timer.periodic(const Duration(milliseconds: 80), (timer) {
      if (_charIndex < widget.placeholderText.length) {
        setState(() {
          _charIndex++;
          _typedPlaceholder = widget.placeholderText.substring(0, _charIndex);
        });
      } else {
        timer.cancel();
        // Restart after a pause
        Future.delayed(const Duration(seconds: 3), () {
          if (mounted) {
            setState(() {
              _charIndex = 0;
              _typedPlaceholder = '';
            });
            _startTypewriter();
          }
        });
      }
    });
  }

  void _startCursorBlink() {
    _cursorTimer = Timer.periodic(const Duration(milliseconds: 530), (timer) {
      if (mounted) {
        setState(() => _showCursor = !_showCursor);
      }
    });
  }

  @override
  void dispose() {
    _borderController.dispose();
    _focusNode.dispose();
    _typewriterTimer?.cancel();
    _cursorTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _borderController,
      builder: (context, child) {
        final borderOpacity = _isFocused ? 0.6 : 0.25;
        final glowOpacity = _isFocused ? 0.15 : 0.05;

        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: const Color(0xFF00FFFF).withValues(alpha: borderOpacity),
              width: 1.5,
            ),
            color: const Color(0xFF0A0A10).withValues(alpha: 0.8),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF00FFFF).withValues(alpha: glowOpacity),
                blurRadius: _isFocused ? 16 : 8,
                spreadRadius: _isFocused ? 2 : 0,
              ),
            ],
          ),
          child: Row(
            children: [
              const Padding(
                padding: EdgeInsets.only(left: 14),
                child: Icon(
                  Icons.search,
                  color: Color(0xFF00FFFF),
                  size: 22,
                  shadows: [Shadow(color: Color(0xFF00FFFF), blurRadius: 6)],
                ),
              ),
              Expanded(
                child: TextField(
                  controller: widget.controller,
                  focusNode: _focusNode,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    letterSpacing: 0.3,
                  ),
                  cursorColor: const Color(0xFF00FFFF),
                  cursorWidth: 2,
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                    hintText: widget.controller.text.isEmpty
                        ? '$_typedPlaceholder${_showCursor && widget.controller.text.isEmpty ? "▌" : ""}'
                        : null,
                    hintStyle: TextStyle(
                      color: const Color(0xFF00FFFF).withValues(alpha: 0.4),
                      fontSize: 14,
                      letterSpacing: 0.5,
                    ),
                  ),
                  onSubmitted: widget.onSubmitted,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
