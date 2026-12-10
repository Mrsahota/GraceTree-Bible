import 'dart:async';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

/// Plays the bundled Grace Tree intro animation in app content.
/// Falls back to the current tree app icon if video playback is unavailable.
class GraceTreeAnimation extends StatefulWidget {
  final double width;
  final double height;
  final BorderRadius borderRadius;
  final bool animationsEnabled;

  const GraceTreeAnimation({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = BorderRadius.zero,
    this.animationsEnabled = true,
  });

  @override
  State<GraceTreeAnimation> createState() => _GraceTreeAnimationState();
}

class _GraceTreeAnimationState extends State<GraceTreeAnimation> {
  late final VideoPlayerController _controller;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.asset('assets/videos/startup.mp4');
    unawaited(_prepareAnimation());
  }

  Future<void> _prepareAnimation() async {
    try {
      await _controller.initialize();
      if (!mounted) {
        await _controller.dispose();
        return;
      }
      await _controller.setLooping(true);
      await _controller.setVolume(0);
      setState(() => _ready = true);
      final reducedMotion = MediaQuery.of(context).disableAnimations;
      if (widget.animationsEnabled && !reducedMotion) {
        await _controller.play();
      }
    } catch (_) {
      // Keep the new tree icon visible if this device/browser cannot play MP4.
      if (mounted) setState(() => _ready = false);
      await _controller.dispose();
    }
  }

  @override
  void dispose() {
    unawaited(_controller.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: ClipRRect(
        borderRadius: widget.borderRadius,
        child: _ready
            ? FittedBox(
                fit: BoxFit.cover,
                clipBehavior: Clip.hardEdge,
                child: SizedBox(
                  width: _controller.value.size.width,
                  height: _controller.value.size.height,
                  child: VideoPlayer(_controller),
                ),
              )
            : Image.asset(
                'assets/images/app_icon.png',
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => const Icon(
                  Icons.park,
                  color: Colors.amber,
                  size: 80,
                ),
              ),
      ),
    );
  }
}
