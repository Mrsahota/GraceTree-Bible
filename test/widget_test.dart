import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:gracetree_bible/main.dart';
import 'package:gracetree_bible/src/data/bible_repository.dart';
import 'package:gracetree_bible/src/data/content_repository.dart';
import 'package:gracetree_bible/src/l10n/app_localizations.dart';
import 'package:gracetree_bible/src/state/app_settings.dart';

Future<(GraceTreeApp, AppSettings)> _buildApp() async {
  SharedPreferences.setMockInitialValues({});
  await AppStrings.ensureLoaded();

  final settings = AppSettings();
  await settings.load();
  settings.trilingual = false;

  await BibleRepository.instance.loadBooks();
  await ContentRepository.instance.load();

  return (
    GraceTreeApp(
      settings: settings,
      startupVideoController: null,
    ),
    settings,
  );
}

void main() {
  testWidgets('App boots to the tree home page in English', (tester) async {
    final (app, _) = await _buildApp();
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();

    expect(find.text('Grace Tree Bible'), findsWidgets);
    expect(find.text('Read Bible'), findsOneWidget);
    expect(find.text('Daily verse'), findsOneWidget);
  });

  testWidgets('Switching language rebuilds the UI in Hindi', (tester) async {
    final (app, settings) = await _buildApp();
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();

    expect(find.text('Read Bible'), findsOneWidget);

    settings.setLanguage(AppLanguage.hi);
    await tester.pumpAndSettle();

    final hindiReadBible = AppStrings.get(AppLanguage.hi, 'readBible');
    expect(find.text(hindiReadBible), findsOneWidget);
  });

  test('Content: verse notes, chapter notes, book notes, topics, daily verse',
      () async {
    await ContentRepository.instance.load();

    final content = ContentRepository.instance;
    expect(content.verseNote('JHN.3.16'), isNotNull);
    expect(content.verseNote('JHN.3.16')!.inLang(AppLanguage.hi), isNotEmpty);
    expect(content.verseNote('JHN.3.16')!.inLang(AppLanguage.pa), isNotEmpty);
    expect(content.chapterNote('GEN', 1), isNotNull);
    expect(content.bookNote('REV'), isNotNull);
    expect(content.topics.length, greaterThanOrEqualTo(10));
    expect(content.dailyVerses.length, 365);

    final daily = content.dailyFor(DateTime(2026, 11, 25));
    expect(daily.book, isNotEmpty);
  });
}