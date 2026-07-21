import 'package:flutter/material.dart';

/// ListTile estilizado con borde izquierdo neón, fondo gradiente,
/// y estado activo con glow completo.
class NeonListTile extends StatelessWidget {
  final Widget? leading;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final bool isActive;
  final VoidCallback? onTap;

  const NeonListTile({
    super.key,
    this.leading,
    required this.title,
    this.subtitle,
    this.trailing,
    this.isActive = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          splashColor: const Color(0xFF00FFFF).withValues(alpha: 0.08),
          highlightColor: const Color(0xFF00FFFF).withValues(alpha: 0.04),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              gradient: LinearGradient(
                colors: isActive
                    ? [
                        const Color(0xFF00FFFF).withValues(alpha: 0.08),
                        const Color(0xFF0A0A10).withValues(alpha: 0.5),
                      ]
                    : [
                        const Color(0xFF0A0A10).withValues(alpha: 0.3),
                        Colors.transparent,
                      ],
              ),
              border: Border(
                left: BorderSide(
                  color: isActive
                      ? const Color(0xFF00FFFF)
                      : const Color(0xFF00FFFF).withValues(alpha: 0.15),
                  width: isActive ? 3 : 2,
                ),
              ),
              boxShadow: isActive
                  ? [
                      BoxShadow(
                        color: const Color(0xFF00FFFF).withValues(alpha: 0.1),
                        blurRadius: 8,
                        spreadRadius: 0,
                      ),
                    ]
                  : null,
            ),
            child: Row(
              children: [
                if (leading != null) ...[
                  leading!,
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          color: isActive ? const Color(0xFF00FFFF) : Colors.white,
                          fontSize: 14,
                          fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                          shadows: isActive
                              ? [const Shadow(color: Color(0xFF00FFFF), blurRadius: 6)]
                              : null,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle!,
                          style: TextStyle(
                            color: isActive
                                ? const Color(0xFF00FFFF).withValues(alpha: 0.7)
                                : Colors.white54,
                            fontSize: 12,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                if (trailing != null) trailing!,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Separador neón sutil para usar entre NeonListTiles
class NeonDivider extends StatelessWidget {
  const NeonDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      height: 0.5,
      color: const Color(0xFF00FFFF).withValues(alpha: 0.08),
    );
  }
}
