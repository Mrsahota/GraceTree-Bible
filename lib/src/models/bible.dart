import '../l10n/app_localizations.dart';

/// One of the 66 books of the Bible, with names/abbreviations in all languages.
class BibleBook {
  final String id; // e.g. "GEN"
  final String testament; // "OT" or "NT"
  final int chapterCount;
  final Map<AppLanguage, String> name;
  final Map<AppLanguage, String> abbr;

  const BibleBook({
    required this.id,
    required this.testament,
    required this.chapterCount,
    required this.name,
    required this.abbr,
  });

  factory BibleBook.fromJson(Map<String, dynamic> j) {
    Map<AppLanguage, String> parseMap(dynamic m) => (m as Map<String, dynamic>)
        .map((k, v) => MapEntry(AppLanguage.values.byName(k), v as String));
    return BibleBook(
      id: j['id'] as String,
      testament: j['testament'] as String,
      chapterCount: j['chapters'] as int,
      name: parseMap(j['name']),
      abbr: parseMap(j['abbr']),
    );
  }

  String nameIn(AppLanguage l) => name[l] ?? name[AppLanguage.en]!;

  String abbrIn(AppLanguage l) => abbr[l] ?? abbr[AppLanguage.en]!;
}

/// The full text of one Bible translation (books -> chapters -> verse strings).
class BibleText {
  final String version;
  final String license;
  final Map<String, List<List<String>>> books;

  /// Name of this Bible version in all three languages.
  final Map<AppLanguage, String> versionName;

  const BibleText({
    required this.version,
    required this.license,
    required this.books,
    this.versionName = const {},
  });

  String versionNameIn(AppLanguage l) => versionName[l] ?? version;

  List<String>? chapterVerses(String bookId, int chapter) {
    final b = books[bookId];
    if (b == null || chapter < 1 || chapter > b.length) return null;
    return b[chapter - 1];
  }

  String? verse(String bookId, int chapter, int verse) {
    final c = chapterVerses(bookId, chapter);
    if (c == null || verse < 1 || verse > c.length) return null;
    return c[verse - 1];
  }
}

/// A book.chapter.verse reference, e.g. VerseRef('JHN', 3, 16) -> "JHN.3.16".
class VerseRef {
  final String book;
  final int chapter;
  final int verse;

  const VerseRef(this.book, this.chapter, this.verse);

  String get key => '$book.$chapter.$verse';

  factory VerseRef.fromKey(String key) {
    final parts = key.split('.');
    return VerseRef(parts[0], int.parse(parts[1]), int.parse(parts[2]));
  }

  @override
  String toString() => '$book $chapter:$verse';
}
