import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/app_localizations.dart';

/// Per-verse manual style: font family index + text color (ARGB int).
class VerseStyle {
  final int fontIndex; // -1 = default font
  final int? color; // ARGB int, null = theme color

  const VerseStyle({this.fontIndex = -1, this.color});

  Map<String, dynamic> toJson() => {'f': fontIndex, 'c': color};

  factory VerseStyle.fromJson(Map<String, dynamic> j) => VerseStyle(
        fontIndex: (j['f'] as int?) ?? -1,
        color: j['c'] as int?,
      );
}

/// All user settings, persisted offline with shared_preferences.
class AppSettings extends ChangeNotifier {
  AppLanguage language = AppLanguage.en;
  String themeId = 'grace';
  String wallpaperId = 'orchard';
  double fontSize = 18;

  /// When true, books/chapters/verses/daily verse are shown in all three
  /// languages together (English / Hindi / Punjabi).
  bool trilingual = true;

  /// Dark mode override: false = light, true = dark. Applied on top of the
  /// chosen theme's brightness so the reader can force either mode.
  bool darkMode = false;

  /// Opening/hero animations on/off (also respects system reduced-motion).
  bool animations = true;

  /// Reading history: "BOOK.CHAPTER" entries, most recent first.
  final List<String> recent = [];

  /// "BOOK.chapter.verse" -> manual font/color for that verse.
  final Map<String, VerseStyle> verseStyles = {};

  /// "BOOK.chapter.verse" -> highlight background color (ARGB int).
  final Map<String, int> highlights = {};

  /// Bookmarked verse keys.
  final Set<String> bookmarks = {};

  /// Last read position ("continue reading").
  String lastBook = 'GEN';
  int lastChapter = 1;

  bool loaded = false;

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    language = _parseLanguage(p.getString('language'));
    themeId = p.getString('theme') ?? 'grace';
    wallpaperId = p.getString('wallpaper') ?? 'orchard';
    fontSize = p.getDouble('fontSize') ?? 18;
    trilingual = p.getBool('trilingual') ?? true;
    darkMode = p.getBool('darkMode') ?? false;
    animations = p.getBool('animations') ?? true;
    recent.addAll(p.getStringList('recent') ?? const []);
    lastBook = p.getString('lastBook') ?? 'GEN';
    lastChapter = p.getInt('lastChapter') ?? 1;
    final vs = p.getString('verseStyles');
    if (vs != null) {
      final m = jsonDecode(vs) as Map<String, dynamic>;
      verseStyles.addAll(m.map((k, v) =>
          MapEntry(k, VerseStyle.fromJson(v as Map<String, dynamic>))));
    }
    final hl = p.getString('highlights');
    if (hl != null) {
      final m = jsonDecode(hl) as Map<String, dynamic>;
      highlights.addAll(m.map((k, v) => MapEntry(k, (v as num).toInt())));
    }
    final bm = p.getStringList('bookmarks');
    if (bm != null) bookmarks.addAll(bm);
    loaded = true;
    notifyListeners();
  }

  Future<void> _persist() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('language', language.code);
    await p.setString('theme', themeId);
    await p.setString('wallpaper', wallpaperId);
    await p.setDouble('fontSize', fontSize);
    await p.setBool('trilingual', trilingual);
    await p.setBool('darkMode', darkMode);
    await p.setBool('animations', animations);
    await p.setStringList('recent', recent);
    await p.setString('lastBook', lastBook);
    await p.setInt('lastChapter', lastChapter);
    await p.setString(
        'verseStyles', jsonEncode(verseStyles.map((k, v) => MapEntry(k, v.toJson()))));
    await p.setString('highlights', jsonEncode(highlights));
    await p.setStringList('bookmarks', bookmarks.toList());
  }

  void _changed() {
    _persist();
    notifyListeners();
  }

  static AppLanguage _parseLanguage(String? code) {
    if (code == null) return AppLanguage.en;
    try {
      return AppLanguage.values.byName(code);
    } catch (_) {
      return AppLanguage.en;
    }
  }

  void setLanguage(AppLanguage l) {
    language = l;
    _changed();
  }

  void setTheme(String id) {
    themeId = id;
    _changed();
  }

  void setWallpaper(String id) {
    wallpaperId = id;
    _changed();
  }

  void setFontSize(double v) {
    fontSize = v;
    _changed();
  }

  void setTrilingual(bool v) {
    trilingual = v;
    _changed();
  }

  void setDarkMode(bool v) {
    darkMode = v;
    _changed();
  }

  void setAnimations(bool v) {
    animations = v;
    _changed();
  }

  void setLastRead(String book, int chapter) {
    lastBook = book;
    lastChapter = chapter;
    final key = '$book.$chapter';
    recent.remove(key);
    recent.insert(0, key);
    if (recent.length > 12) recent.removeLast();
    _persist();
  }

  void setVerseFont(String key, int fontIndex) {
    final cur = verseStyles[key] ?? const VerseStyle();
    verseStyles[key] = VerseStyle(fontIndex: fontIndex, color: cur.color);
    _changed();
  }

  void setVerseColor(String key, int? color) {
    final cur = verseStyles[key] ?? const VerseStyle();
    verseStyles[key] = VerseStyle(fontIndex: cur.fontIndex, color: color);
    _changed();
  }

  void clearVerseStyle(String key) {
    verseStyles.remove(key);
    _changed();
  }

  void setHighlight(String key, int? color) {
    if (color == null) {
      highlights.remove(key);
    } else {
      highlights[key] = color;
    }
    _changed();
  }

  bool isBookmarked(String key) => bookmarks.contains(key);

  void toggleBookmark(String key) {
    if (bookmarks.contains(key)) {
      bookmarks.remove(key);
    } else {
      bookmarks.add(key);
    }
    _changed();
  }

  void clearMarks() {
    verseStyles.clear();
    highlights.clear();
    _changed();
  }

  Future<void> resetAll() async {
    final p = await SharedPreferences.getInstance();
    await p.clear();
    language = AppLanguage.en;
    themeId = 'grace';
    wallpaperId = 'orchard';
    fontSize = 18;
    trilingual = true;
    darkMode = false;
    animations = true;
    recent.clear();
    lastBook = 'GEN';
    lastChapter = 1;
    verseStyles.clear();
    highlights.clear();
    bookmarks.clear();
    notifyListeners();
  }
}
