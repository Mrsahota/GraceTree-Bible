import 'package:flutter/material.dart';

import 'src/audio/audio_bible.dart';
import 'src/data/bible_repository.dart';
import 'src/data/content_repository.dart';
import 'src/l10n/app_localizations.dart';
import 'src/screens/home_screen.dart';
import 'src/screens/splash_screen.dart';
import 'src/state/app_settings.dart';
import 'src/themes/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Load trilingual UI strings, book metadata and study content up front;
  // the full Bible texts are parsed lazily (off the main thread) on demand.
  await AppStrings.ensureLoaded();
  final settings = AppSettings();
  await settings.load();
  await BibleRepository.instance.loadBooks();
  await ContentRepository.instance.load();
  await AudioBibleService.instance.setLanguage(settings.language);
  runApp(GraceTreeApp(settings: settings));
}

class GraceTreeApp extends StatelessWidget {
  final AppSettings settings;

  const GraceTreeApp({super.key, required this.settings});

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
            theme: buildTheme(themeById(settings.themeId)),
            home: SplashScreen(settings: settings),
          ),
        );
      },
    );
  }
}
