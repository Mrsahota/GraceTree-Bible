import 'dart:async';

import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../state/app_settings.dart';
import 'home_screen.dart';

/// Opening animation: a golden light appears, the grace-tree artwork fades
/// and scales in, then the logo + tagline fade in; tap to skip.
/// Skipped entirely when animations are off or the OS requests reduced motion.
class SplashScreen extends StatefulWidget {
  final AppSettings settings;

  const SplashScreen({super.key, required this.settings});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  Timer? _reducedMotionTimer;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1800));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final reduced = MediaQuery.of(context).disableAnimations;
      if (widget.settings.animations && !reduced) {
        _c.forward().whenComplete(_go);
      } else {
        // Keep a still, fully visible branded splash briefly when animations
        // are disabled or the OS requests reduced motion; never flash straight
        // from startup to the reader.
        _c.value = 1;
        _reducedMotionTimer = Timer(const Duration(milliseconds: 600), _go);
      }
    });
  }

  void _go() {
    if (_navigated || !mounted) return;
    _navigated = true;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => HomeScreen(settings: widget.settings)),
    );
  }

  @override
  void dispose() {
    _reducedMotionTimer?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations(widget.settings.language,
        trilingual: widget.settings.trilingual);
    final light = CurvedAnimation(parent: _c, curve: const Interval(0.0, 0.25));
    final hero = CurvedAnimation(parent: _c, curve: const Interval(0.15, 0.6));
    final title = CurvedAnimation(parent: _c, curve: const Interval(0.6, 1.0));

    return GestureDetector(
      onTap: _go,
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF08210F), Color(0xFF0B2E1A), Color(0xFF123B22)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 1. golden light
                FadeTransition(
                  opacity: light,
                  child: ScaleTransition(
                    scale: Tween(begin: 0.2, end: 1.0).animate(light),
                    child: Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.amber,
                        boxShadow: [
                          BoxShadow(
                              color: Colors.amberAccent,
                              blurRadius: 46,
                              spreadRadius: 22),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 26),
                // 2-5. tree artwork (roots/branches/leaves/sunlight baked in)
                FadeTransition(
                  opacity: hero,
                  child: ScaleTransition(
                    scale: Tween(begin: 0.92, end: 1.0).animate(hero),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Image.asset('assets/images/grace_tree_hero.png',
                          height: 260,
                          width: 260,
                          cacheWidth: 512,
                          cacheHeight: 512,
                          fit: BoxFit.cover,
                          errorBuilder: (c, e, s) => const Icon(
                              Icons.park, size: 120, color: Colors.amber)),
                    ),
                  ),
                ),
                const SizedBox(height: 26),
                // 6. logo + tagline
                FadeTransition(
                  opacity: title,
                  child: Column(
                    children: [
                      Text(
                        loc.t3('appName'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.amber,
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: Text(
                          loc.t3('tagline'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 13, height: 1.4),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
