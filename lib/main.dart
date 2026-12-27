import 'dart:async';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import 'src/audio/audio_bible.dart';
import 'src/data/bible_repository.dart';
import 'src/data/content_repository.dart';
import 'src/l10n/app_localizations.dart';
import 'src/screens/splash_screen.dart';
import 'src/state/app_settings.dart';
import 'src/themes/ocean_glass_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Render a branded loading page immediately instead of leaving a white
  // screen while the offline Bible assets and saved preferences are loaded.
  runApp(const GraceTreeBootstrap());
}

class GraceTreeBootstrap extends StatefulWidget {
  const GraceTreeBootstrap({super.key});

  @override
  State<GraceTreeBootstrap> createState() => _GraceTreeBootstrapState();
}

class _GraceTreeBootstrapState extends State<GraceTreeBootstrap> {
  final AppSettings _settings = AppSettings();
  Object? _loadError;
  VideoPlayerController? _startupVideo;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _loadApp();
  }

  Future<void> _loadApp() async {
    setState(() {
      _ready = false;
      _loadError = null;
    });
    try {
      await AppStrings.ensureLoaded();
      await _settings.load();
      // Load Bible metadata and warm the supplied MP4 in parallel. This keeps
      // the small launch icon from appearing again as a second splash fallback.
      await Future.wait<void>([
        BibleRepository.instance.loadBooks(),
        ContentRepository.instance.load(),
        _prepareStartupVideo(),
      ]);
      if (!mounted) return;
      setState(() => _ready = true);
      // TTS engine initialization may be slow on some devices; do not hold up
      // the first frame or the opening animation while it configures a voice.
      unawaited(_configureAudioLanguage());
    } catch (error) {
      if (!mounted) return;
      setState(() => _loadError = error);
    }
  }

  Future<void> _prepareStartupVideo() async {
    if (_startupVideo?.value.isInitialized == true) return;
    final controller = VideoPlayerController.asset('assets/videos/startup.mp4');
    try {
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      await controller.setLooping(false);
      await controller.setVolume(0);
      _startupVideo = controller;
    } catch (_) {
      // SplashScreen will use its tree-icon fallback if video is unavailable.
      await controller.dispose();
    }
  }

  Future<void> _configureAudioLanguage() async {
    try {
      await AudioBibleService.instance.setLanguage(_settings.language);
    } catch (_) {
      // Audio is optional. A device without a configured TTS voice can still
      // read the Bible and use the rest of the app normally.
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_ready) {
      return GraceTreeApp(
        settings: _settings,
        startupVideoController: _startupVideo,
      );
    }

    return MaterialApp(
      title: 'Grace Tree Bible',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: OceanGlassTheme.darkPrimaryAccent,
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: OceanGlassTheme.darkBgStart,
      ),
      home: _StartupLoadingScreen(error: _loadError, onRetry: _loadApp),
    );
  }
}

class _StartupLoadingScreen extends StatelessWidget {
  final Object? error;
  final VoidCallback onRetry;

  const _StartupLoadingScreen({required this.error, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final hasError = error != null;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: Image.asset(
                    'assets/images/app_icon.png',
                    width: 112,
                    height: 112,
                    cacheWidth: 224,
                    cacheHeight: 224,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => const Icon(
                      Icons.park,
                      size: 112,
                      color: Color(0xFFD5A638),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'GRACE TREE BIBLE',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFFFFD36A),
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.1,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  hasError
                      ? 'Could not load the offline Bible data.'
                      : 'Preparing your offline Bible…',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70),
                ),
                if (hasError) ...[
                  const SizedBox(height: 8),
                  Text(
                    '$error',
                    textAlign: TextAlign.center,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white54, fontSize: 12),
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Try again'),
                  ),
                ] else ...[
                  const SizedBox(height: 26),
                  const SizedBox(
                    width: 30,
                    height: 30,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Color(0xFFFFD36A),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class GraceTreeApp extends StatelessWidget {
  final AppSettings settings;
  final VideoPlayerController? startupVideoController;

  const GraceTreeApp({
    super.key,
    required this.settings,
    required this.startupVideoController,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        final loc = AppLocalizations(settings.language,
            trilingual: settings.trilingual);
        return LocalizationScope(
          loc: loc,
          child: MaterialApp(
            title: 'Grace Tree Bible',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              useMaterial3: true,
              brightness: settings.darkMode ? Brightness.dark : Brightness.light,
              colorScheme: ColorScheme.fromSeed(
                seedColor: settings.darkMode
                    ? OceanGlassTheme.darkPrimaryAccent
                    : OceanGlassTheme.lightPrimaryAccent,
                brightness: settings.darkMode ? Brightness.dark : Brightness.light,
              ),
              scaffoldBackgroundColor: settings.darkMode
                  ? OceanGlassTheme.darkBgStart
                  : OceanGlassTheme.lightBgStart,
            ),
            home: SplashScreen(
              settings: settings,
              preloadedVideoController: startupVideoController,
            ),
          ),
        );
      },
    );
  }
}
