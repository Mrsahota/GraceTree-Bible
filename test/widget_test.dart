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
    GraceTreeApp(settings: settings, startupVideoController: null),
    settings,
  );
}

void main() {
  testWidgets('App boots to the home page', (tester) async {
    final (app, _) = await _buildApp();
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();

    expect(find.text('Grace Tree Bible'), findsWidgets);
    expect(find.text('Read Bible'), findsOneWidget);
    expect(find.text('Daily verse'), findsOneWidget);
  });

  testWidgets('Switching language displays Hindi labels', (tester) async {
    final (app, settings) = await _buildApp();
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();

    settings.setLanguage(AppLanguage.hi);
    await tester.pumpAndSettle();

    expect(
      find.text(AppStrings.get(AppLanguage.hi, 'readBible')),
      findsOneWidget,
    );
  });

  test('Daily verse content contains 365 entries', () async {
    await ContentRepository.instance.load();
    expect(ContentRepository.instance.dailyVerses.length, 365);
  });
}