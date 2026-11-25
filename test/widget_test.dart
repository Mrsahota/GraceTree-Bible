// Smoke tests for Grace Tree Bible.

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
  await BibleRepository.instance.loadBooks();
  await ContentRepository.instance.load();
  return (GraceTreeApp(settings: settings), settings);
}

void main() {
  testWidgets('App boots to the tree home page in English', (tester) async {
    final (app, _) = await _buildApp();
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();

    expect(find.text('Grace Tree Bible'), findsWidgets);
    expect(find.text('Read Bible'), findsOneWidget);
    expect(find.text('Daily Verse'), findsOneWidget);
    expect(find.text('Audio Bible'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
  });

  testWidgets('Switching language rebuilds the UI in Hindi', (tester) async {
    final (app, settings) = await _buildApp();
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();
    expect(find.text('Read Bible'), findsOneWidget);

    settings.setLanguage(AppLanguage.hi);
    await tester.pumpAndSettle();

    // "Read Bible" in Hindi from assets/content/ui_strings.json
    final hi = AppStrings.get(AppLanguage.hi, 'readBible');
    expect(find.text(hi), findsOneWidget);
  });

  test('Bible data: 66 books, John 3:16 in all languages, Psalm 119 has 176 verses',
      () async {
    await AppStrings.ensureLoaded();
    await BibleRepository.instance.loadBooks();
    final repo = BibleRepository.instance;
    expect(repo.books.length, 66);

    final en = await repo.text(AppLanguage.en);
    final hi = await repo.text(AppLanguage.hi);
    final pa = await repo.text(AppLanguage.pa);
    expect(en.verse('JHN', 3, 16), contains('only begotten Son'));
    expect(hi.verse('JHN', 3, 16), isNotEmpty);
    expect(pa.verse('JHN', 3, 16), isNotEmpty);
    expect(en.chapterVerses('GEN', 1)!.length, 31);
    expect(en.chapterVerses('PSA', 119)!.length, 176);
  });

  test('Content: verse notes, chapter notes, book notes, topics, daily verse',
      () async {
    await ContentRepository.instance.load();
    final c = ContentRepository.instance;
    expect(c.verseNote('JHN.3.16'), isNotNull);
    expect(c.verseNote('JHN.3.16')!.inLang(AppLanguage.hi), isNotEmpty);
    expect(c.verseNote('JHN.3.16')!.inLang(AppLanguage.pa), isNotEmpty);
    expect(c.chapterNote('GEN', 1), isNotNull);
    expect(c.bookNote('REV'), isNotNull);
    expect(c.topics.length, greaterThanOrEqualTo(10));
    expect(c.dailyVerses.length, 30);
    final d = c.dailyFor(DateTime(2026, 11, 25));
    expect(d.book, isNotEmpty);
  });
}
