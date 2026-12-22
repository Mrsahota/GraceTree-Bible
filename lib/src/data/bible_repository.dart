import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../l10n/app_localizations.dart';
import '../models/bible.dart';

/// Singleton access to the offline Bible data bundled in assets/bible/.
class BibleRepository {
  BibleRepository._();

  static final BibleRepository instance = BibleRepository._();

  List<BibleBook>? _books;
  final Map<AppLanguage, BibleText> _texts = {};

  bool get loaded => _books != null;

  List<BibleBook> get books => _books ?? const [];

  Future<void> loadBooks() async {
    if (_books != null) return;
    final raw = await rootBundle.loadString('assets/bible/books.json');
    final j = jsonDecode(raw) as Map<String, dynamic>;
    _books = (j['books'] as List<dynamic>)
        .map((e) => BibleBook.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  BibleBook book(String id) => books.firstWhere(
        (b) => b.id == id,
        orElse: () => books.first,
      );

  /// Full text of one translation (parsed off the main thread, then cached).
  Future<BibleText> text(AppLanguage lang) async {
    final cached = _texts[lang];
    if (cached != null) return cached;
    final raw = await rootBundle.loadString('assets/bible/${lang.code}.json');
    final parsed = await compute(_parseBibleText, raw);
    _texts[lang] = parsed;
    return parsed;
  }

  Future<List<String>> chapter(
      AppLanguage lang, String bookId, int chapter) async {
    final t = await text(lang);
    final verses = t.chapterVerses(bookId, chapter) ?? const [];
    return verses.map(sanitizeUsfm).toList();
  }

  Future<String?> verse(
      AppLanguage lang, String bookId, int chapter, int verse) async {
    final t = await text(lang);
    return t.verse(bookId, chapter, verse);
  }

  String displayRef(AppLanguage lang, VerseRef ref) {
    final b = book(ref.book);
    return '${b.nameIn(lang)} ${ref.chapter}:${ref.verse}';
  }
}

BibleText _parseBibleText(String raw) {
  final j = jsonDecode(raw) as Map<String, dynamic>;
  final booksRaw = j['books'] as Map<String, dynamic>;
  final books = booksRaw.map((k, v) => MapEntry(
        k,
        (v as List<dynamic>)
            .map((ch) => (ch as List<dynamic>).map((s) => s as String).toList())
            .toList(),
      ));
  final vnRaw = j['versionName'] as Map<String, dynamic>?;
  return BibleText(
    version: j['version'] as String,
    license: j['license'] as String,
    books: books,
    versionName: vnRaw == null
        ? const {}
        : vnRaw.map((k, v) => MapEntry(AppLanguage.values.byName(k), v as String)),
  );
}

/// Strips USFM markup (e.g. `\+wj ... \+wj*` word-join pairs and other USFM
/// markers) from verse text so readers see clean, readable scripture.
///
/// USFM markers appear as backslash-delimited tokens. This keeps every
/// visible character intact while dropping the markup itself, so Devanagari
/// matras and punctuation are preserved exactly as translated.
String sanitizeUsfm(String text) {
  // Remove USFM markers (backslash-delimited tokens such as \+wj and \+wj*).
  text = text.replaceAllMapped(RegExp(r'\\[^\s]*'), (m) => '');
  // Collapse any double spaces left behind by removed markers.
  text = text.replaceAll(RegExp(r'\s+'), ' ');
  return text.trim();
}
