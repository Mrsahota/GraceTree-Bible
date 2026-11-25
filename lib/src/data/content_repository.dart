import 'dart:convert';

import 'package:flutter/services.dart';

import '../l10n/app_localizations.dart';
import '../models/bible.dart';

/// A string available in English, Hindi and Punjabi.
class Trilingual {
  final Map<AppLanguage, String> values;

  const Trilingual(this.values);

  factory Trilingual.fromJson(Map<String, dynamic> j) => Trilingual(
        j.map((k, v) => MapEntry(AppLanguage.values.byName(k), v as String)),
      );

  String inLang(AppLanguage l) => values[l] ?? values[AppLanguage.en] ?? '';
}

/// A study topic with a trilingual title/body and related verse references.
class StudyTopic {
  final String id;
  final Trilingual title;
  final Trilingual body;
  final List<String> verses; // keys like "JHN.3.16"

  const StudyTopic({
    required this.id,
    required this.title,
    required this.body,
    required this.verses,
  });

  factory StudyTopic.fromJson(Map<String, dynamic> j) => StudyTopic(
        id: j['id'] as String,
        title: Trilingual.fromJson(j['title'] as Map<String, dynamic>),
        body: Trilingual.fromJson(j['body'] as Map<String, dynamic>),
        verses: (j['verses'] as List<dynamic>).map((e) => e as String).toList(),
      );
}

/// Singleton access to the bundled study content (notes, topics, daily verses).
class ContentRepository {
  ContentRepository._();

  static final ContentRepository instance = ContentRepository._();

  Map<String, Trilingual>? _verseNotes;
  Map<String, Trilingual>? _chapterNotes;
  Map<String, Trilingual>? _bookNotes;
  List<StudyTopic>? _topics;
  List<String>? _daily;

  bool get loaded => _verseNotes != null;

  Future<void> load() async {
    if (loaded) return;
    _verseNotes = await _loadTriMap('assets/content/verse_notes.json');
    _chapterNotes = await _loadTriMap('assets/content/chapter_notes.json');
    _bookNotes = await _loadTriMap('assets/content/book_notes.json');
    final topicsRaw = await rootBundle.loadString('assets/content/topics.json');
    final tj = jsonDecode(topicsRaw) as Map<String, dynamic>;
    _topics = (tj['topics'] as List<dynamic>)
        .map((e) => StudyTopic.fromJson(e as Map<String, dynamic>))
        .toList();
    final dailyRaw = await rootBundle.loadString('assets/content/daily.json');
    final dj = jsonDecode(dailyRaw) as Map<String, dynamic>;
    _daily = (dj['verses'] as List<dynamic>).map((e) => e as String).toList();
  }

  Future<Map<String, Trilingual>> _loadTriMap(String path) async {
    final raw = await rootBundle.loadString(path);
    final j = jsonDecode(raw) as Map<String, dynamic>;
    return j.map((k, v) =>
        MapEntry(k, Trilingual.fromJson(v as Map<String, dynamic>)));
  }

  /// Verse-to-verse note explaining the verse for today's situations.
  Trilingual? verseNote(String verseKey) => _verseNotes?[verseKey];

  /// Short conclusion for a chapter (key chapters), e.g. chapterNote('GEN', 1).
  Trilingual? chapterNote(String bookId, int chapter) =>
      _chapterNotes?['$bookId.$chapter'];

  /// Study note for a whole book.
  Trilingual? bookNote(String bookId) => _bookNotes?[bookId];

  List<StudyTopic> get topics => _topics ?? const [];

  List<String> get dailyVerses => _daily ?? const [];

  /// Deterministic verse of the day for [date].
  VerseRef dailyFor(DateTime date) {
    final list = dailyVerses;
    if (list.isEmpty) return const VerseRef('JHN', 3, 16);
    final start = DateTime(date.year, 1, 1);
    final dayOfYear = date.difference(start).inDays + 1;
    return VerseRef.fromKey(list[(dayOfYear - 1) % list.length]);
  }
}
