import 'dart:async';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../l10n/app_localizations.dart';
import '../state/app_settings.dart';
import 'home_screen.dart';

/// Full-screen branded MP4 intro. The native Android launch window uses the
/// small tree app icon; this screen then plays the supplied animation.
class SplashScreen extends StatefulWidget {
  final AppSettings settings;
  final VideoPlayerController? preloadedVideoController;

  const SplashScreen({
    super.key,
    required this.settings,
    this.preloadedVideoController,
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _intro;
  Timer? _reducedMotionTimer;
  VideoPlayerController? _videoController;
  bool _videoReady = false;
  bool _allowVideoPlayback = false;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _intro = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    );
    final preloaded = widget.preloadedVideoController;
    if (preloaded?.value.isInitialized == true) {
      _videoController = preloaded;
      _videoReady = true;
    } else {
      unawaited(_startIntroVideo());
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final reduced = MediaQuery.of(context).disableAnimations;
      // The requested startup MP4 is independent of the optional in-app
      // animation setting; honor only the operating-system reduced-motion flag.
      if (!reduced) {
        _allowVideoPlayback = true;
        final controller = _videoController;
        if (controller != null) unawaited(controller.play());
        // Keep the opening responsive: the app proceeds after a short preview,
        // not after waiting for the complete MP4 file.
        _intro.forward().whenComplete(_go);
      } else {
        _intro.value = 1;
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
      await controller.setVolume(0);
      _videoController = controller;
      setState(() => _videoReady = true);
      if (_allowVideoPlayback && mounted) await controller.play();
    } catch (_) {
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
    _intro.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations(widget.settings.language,
        trilingual: widget.settings.trilingual);
    final titleOpacity = Tween<double>(begin: 0.86, end: 1).animate(
      CurvedAnimation(parent: _intro, curve: const Interval(0.15, 0.65)),
    );

    return GestureDetector(
      onTap: _go,
      child: Scaffold(
        backgroundColor: const Color(0xFF0B2E1A),
        body: Stack(
          fit: StackFit.expand,
          children: [
            if (_videoReady && _videoController != null)
              FittedBox(
                fit: BoxFit.cover,
                clipBehavior: Clip.hardEdge,
                child: SizedBox(
                  width: _videoController!.value.size.width,
                  height: _videoController!.value.size.height,
                  child: VideoPlayer(_videoController!),
                ),
              )
            else
              Center(
                child: Image.asset(
                  'assets/images/app_icon.png',
                  width: 176,
                  height: 176,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => const Icon(
                    Icons.park,
                    color: Colors.amber,
                    size: 120,
                  ),
                ),
              ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0x44000000),
                    Color(0x00000000),
                    Color(0xAA000000),
                  ],
                  stops: [0, 0.48, 1],
                ),
              ),
            ),
            SafeArea(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: FadeTransition(
                  opacity: titleOpacity,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 42),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          loc.t3('appName'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.amber,
                            fontFamilyFallback: [
                              'GT Devanagari Sans',
                              'GT Gurmukhi Sans',
                              'GT Sans Fallback',
                            ],
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          loc.t3('tagline'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontFamilyFallback: [
                              'GT Devanagari Sans',
                              'GT Gurmukhi Sans',
                              'GT Sans Fallback',
                            ],
                            fontSize: 13,
                            height: 1.4,
                            shadows: [
                              Shadow(color: Colors.black87, blurRadius: 8),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
