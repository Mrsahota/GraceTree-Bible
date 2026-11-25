import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// The three languages of Grace Tree Bible.
enum AppLanguage { en, hi, pa }

extension AppLanguageX on AppLanguage {
  String get code => name;

  String get englishName => ['English', 'Hindi', 'Punjabi'][index];

  /// Native display name of the language.
  String get nativeName => ['English', 'हिंदी', 'ਪੰਜਾਬੀ'][index];

  /// Locale used by the device text-to-speech engine for the audio Bible.
  String get ttsLocale => ['en-IN', 'hi-IN', 'pa-IN'][index];
}

/// Loads and holds the trilingual UI strings from assets/content/ui_strings.json.
class AppStrings {
  static Map<String, Map<String, String>> _data = const {};
  static bool loaded = false;

  static Future<void> ensureLoaded() async {
    if (loaded) return;
    final raw = await rootBundle.loadString('assets/content/ui_strings.json');
    final j = jsonDecode(raw) as Map<String, dynamic>;
    _data = j.map((key, value) => MapEntry(
          key,
          (value as Map<String, dynamic>)
              .map((k, v) => MapEntry(k, v as String)),
        ));
    loaded = true;
  }

  static String get(AppLanguage lang, String key) {
    final entry = _data[key];
    if (entry == null) return key;
    return entry[lang.code] ?? entry['en'] ?? key;
  }
}

/// Synchronous accessor for localized UI strings in the current language.
class AppLocalizations {
  AppLocalizations(this.language, {this.trilingual = false});

  final AppLanguage language;

  /// True in "All 3 languages" mode.
  final bool trilingual;

  String t(String key) => AppStrings.get(language, key);

  /// Label in all three languages joined with ' | ' when trilingual mode is on.
  String t3(String key) => trilingual
      ? AppLanguage.values.map((l) => AppStrings.get(l, key)).join(' | ')
      : t(key);
}

/// InheritedWidget that exposes the current [AppLocalizations].
class LocalizationScope extends InheritedWidget {
  const LocalizationScope({super.key, required this.loc, required super.child});

  final AppLocalizations loc;

  static AppLocalizations of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<LocalizationScope>();
    return scope?.loc ?? AppLocalizations(AppLanguage.en);
  }

  @override
  bool updateShouldNotify(LocalizationScope oldWidget) =>
      loc.language != oldWidget.loc.language ||
      loc.trilingual != oldWidget.loc.trilingual;
}
