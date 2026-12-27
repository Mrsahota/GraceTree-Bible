import 'dart:ui';
import 'package:flutter/material.dart';
import '../themes/ocean_glass_theme.dart';

/// Unifies the background and ambient animations for the Ocean Blue design system.
/// Ensures bounded constraints are passed to the body for instant rendering.
class OceanGlassScaffold extends StatefulWidget {
  final Widget body;
  final PreferredSizeWidget? appBar;
  final bool animationsEnabled;
  final bool isDark;
  final bool useSafeArea;

  const OceanGlassScaffold({
    super.key,
    required this.body,
    this.appBar,
    required this.animationsEnabled,
    required this.isDark,
    this.useSafeArea = true,
  });

  @override
  State<OceanGlassScaffold> createState() => _OceanGlassScaffoldState();
}

class _OceanGlassScaffoldState extends State<OceanGlassScaffold>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 15),
    );
    if (widget.animationsEnabled) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(OceanGlassScaffold oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animationsEnabled != oldWidget.animationsEnabled) {
      if (widget.animationsEnabled) {
        _controller.repeat(reverse: true);
      } else {
        _controller.stop();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bodyContent = widget.useSafeArea ? SafeArea(child: widget.body) : widget.body;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: widget.appBar,
      body: Stack(
        children: [
          // Fixed background gradient
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: OceanGlassTheme.getGradient(widget.isDark),
              ),
            ),
          ),

          // Animated ambient glow orbs
          if (widget.animationsEnabled)
            AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return Stack(
                  children: [
                    // Top right orb
                    Positioned(
                      top: -120 + (_controller.value * 60),
                      right: -120 + (_controller.value * 60),
                      child: _GlowOrb(isDark: widget.isDark),
                    ),
                    // Bottom left orb
                    Positioned(
                      bottom: -150 + (_controller.value * 80),
                      left: -150 + (_controller.value * 80),
                      child: _GlowOrb(isDark: widget.isDark, size: 400),
                    ),
                  ],
                );
              },
            ),

          // Interactive content - always filling the screen to provide constraints
          Positioned.fill(
            child: bodyContent,
          ),
        ],
      ),
    );
  }
}

class _GlowOrb extends StatelessWidget {
  final bool isDark;
  final double size;

  const _GlowOrb({required this.isDark, this.size = 320});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: (isDark
                ? OceanGlassTheme.darkPrimaryAccent
                : OceanGlassTheme.lightPrimaryAccent)
            .withValues(alpha: isDark ? 0.07 : 0.12),
      ),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 60, sigmaY: 60),
        child: const SizedBox.expand(),
      ),
    );
  }
}
