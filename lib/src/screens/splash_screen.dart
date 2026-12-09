import 'dart:async';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../l10n/app_localizations.dart';
import '../state/app_settings.dart';
import 'home_screen.dart';

/// Opening animation: golden light and the bundled intro MP4 appear, then the
/// logo + tagline fade in; tap to skip. MP4 startup is asynchronous.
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
  VideoPlayerController? _videoController;
  bool _videoReady = false;
  bool _allowVideoPlayback = false;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1800));
    // Prepare the MP4 alongside the splash's first frame. This avoids spending
    // most of the short intro waiting for older Android decoders to initialize.
    if (widget.settings.animations) unawaited(_startIntroVideo());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final reduced = MediaQuery.of(context).disableAnimations;
      if (widget.settings.animations && !reduced) {
        _allowVideoPlayback = true;
        final controller = _videoController;
        if (controller != null) unawaited(controller.play());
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

  Future<void> _startIntroVideo() async {
    final controller = VideoPlayerController.asset('assets/videos/startup.mp4');
    try {
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      await controller.setLooping(false);
      _videoController = controller;
      setState(() => _videoReady = true);
      // Playback starts only after system reduced-motion settings are checked.
      if (_allowVideoPlayback && mounted) await controller.play();
    } catch (_) {
      // Keep the existing hero image if this device can't decode the MP4.
      if (identical(_videoController, controller)) _videoController = null;
      await controller.dispose();
      if (mounted) setState(() => _videoReady = false);
    }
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
    final controller = _videoController;
    _videoController = null;
    if (controller != null) unawaited(controller.dispose());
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
    // Keep the logo and title visible on the first frame; only gently brighten
    // them during the intro so a slow tablet never shows empty green by itself.
    final heroOpacity = Tween<double>(begin: 0.88, end: 1).animate(hero);
    final titleOpacity = Tween<double>(begin: 0.88, end: 1).animate(title);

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
                  opacity: heroOpacity,
                  child: ScaleTransition(
                    scale: Tween(begin: 0.92, end: 1.0).animate(hero),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: _videoReady && _videoController != null
                          ? SizedBox(
                              width: 260,
                              child: AspectRatio(
                                aspectRatio: _videoController!.value.aspectRatio,
                                child: VideoPlayer(_videoController!),
                              ),
                            )
                          : Image.asset('assets/images/grace_tree_hero.png',
                              height: 260,
                              width: 260,
                              cacheWidth: 512,
                              cacheHeight: 512,
                              fit: BoxFit.cover,
                              errorBuilder: (c, e, s) => const Icon(
                                  Icons.park,
                                  size: 120,
                                  color: Colors.amber)),
                    ),
                  ),
                ),
                const SizedBox(height: 26),
                // 6. logo + tagline
                FadeTransition(
                  opacity: titleOpacity,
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
