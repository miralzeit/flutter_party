import 'package:flutter/material.dart';

/// The Hafla brand mark — a rounded-square badge carrying the teal→pink brand
/// gradient with a celebration glyph and a gold spark, optionally beside the
/// "Hafla" wordmark. Built from the app's Material 3 palette (primary teal
/// #296678, secondary pink #924178, tertiary gold #F2BD6E).
class HaflaLogo extends StatelessWidget {
  const HaflaLogo({
    super.key,
    this.size = 44,
    this.showWordmark = false,
    this.wordmarkColor,
  });

  final double size;
  final bool showWordmark;
  final Color? wordmarkColor;

  @override
  Widget build(BuildContext context) {
    final badge = _HaflaBadge(size: size);
    if (!showWordmark) return badge;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        badge,
        SizedBox(width: size * 0.30),
        Text(
          'Hafla',
          style: TextStyle(
            fontSize: size * 0.66,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.5,
            height: 1,
            color: wordmarkColor ?? Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}

class _HaflaBadge extends StatelessWidget {
  const _HaflaBadge({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF296678), Color(0xFF924178)],
              ),
              borderRadius: BorderRadius.circular(size * 0.30),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF296678).withValues(alpha: 0.30),
                  blurRadius: size * 0.28,
                  offset: Offset(0, size * 0.12),
                ),
              ],
            ),
            child: Center(
              child: Icon(
                Icons.celebration_rounded,
                color: Colors.white,
                size: size * 0.52,
              ),
            ),
          ),
          // Gold spark in the corner.
          Positioned(
            right: -size * 0.08,
            top: -size * 0.08,
            child: Icon(
              Icons.auto_awesome_rounded,
              color: const Color(0xFFF2BD6E),
              size: size * 0.36,
            ),
          ),
        ],
      ),
    );
  }
}
