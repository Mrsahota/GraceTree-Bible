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
    return t.chapterVerses(bookId, chapter) ?? const [];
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
