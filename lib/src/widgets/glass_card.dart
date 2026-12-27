import 'dart:ui';
import 'package:flutter/material.dart';
import '../themes/ocean_glass_theme.dart';

/// Reusable glassmorphic card for the Ocean Blue design system.
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final double? opacityOverride;
  final bool animationsEnabled;
  final bool isDark;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 16.0,
    this.opacityOverride,
    required this.animationsEnabled,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final decoration = BoxDecoration(
      color: (isDark ? OceanGlassTheme.darkGlassFill : OceanGlassTheme.lightGlassFill)
          .withValues(alpha: opacityOverride ?? (isDark ? 0.55 : 0.72)),
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(
        color: isDark ? OceanGlassTheme.darkGlassBorder : OceanGlassTheme.lightGlassBorder,
        width: 1.0,
      ),
    );

    if (animationsEnabled) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: Container(
            decoration: decoration,
            padding: padding,
            child: child,
          ),
        ),
      );
    }

    return Container(
      decoration: decoration.copyWith(
        color: isDark ? const Color(0xFF0B1F33) : Colors.white,
      ),
      padding: padding,
      child: child,
    );
  }
}
