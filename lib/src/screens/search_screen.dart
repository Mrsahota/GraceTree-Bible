import 'package:flutter/material.dart';

import '../data/bible_repository.dart';
import '../l10n/app_localizations.dart';
import '../models/bible.dart';
import '../state/app_settings.dart';
import 'reader_screen.dart';

/// Offline full-Bible word/phrase search. In "All 3 languages" mode it
/// searches English + Hindi + Punjabi and labels each result.
class SearchScreen extends StatefulWidget {
  final AppSettings settings;

  const SearchScreen({super.key, required this.settings});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class SearchHit {
  final AppLanguage lang;
  final String bookId;
  final int chapter;
  final int verse;
  final String text;

  const SearchHit(this.lang, this.bookId, this.chapter, this.verse, this.text);
}

class _SearchScreenState extends State<SearchScreen> {
  final _ctrl = TextEditingController();
  Future<List<SearchHit>>? _future;

  void _doSearch() {
    final q = _ctrl.text.trim().toLowerCase();
    if (q.length < 2) return;
    final langs = widget.settings.trilingual
        ? AppLanguage.values.toList()
        : [widget.settings.language];
    setState(() {
      _future = () async {
        final repo = BibleRepository.instance;
        final hits = <SearchHit>[];
        for (final l in langs) {
          final t = await repo.text(l);
          final ql = q;
          for (final entry in t.books.entries) {
            final chapters = entry.value;
            for (var c = 0; c < chapters.length; c++) {
              final verses = chapters[c];
              for (var v = 0; v < verses.length; v++) {
                if (verses[v].toLowerCase().contains(ql)) {
                  hits.add(SearchHit(l, entry.key, c + 1, v + 1, verses[v]));
                  if (hits.length >= 200) return hits;
                }
              }
            }
          }
        }
        return hits;
      }();
    });
  }

  @override
  Widget build(BuildContext context) {
    final loc = LocalizationScope.of(context);
    final lang = widget.settings.language;
    final repo = BibleRepository.instance;

    return Scaffold(
      appBar: AppBar(title: Text(loc.t3('search'))),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _ctrl,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _doSearch(),
              decoration: InputDecoration(
                labelText: loc.t('search'),
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _ctrl.clear();
                    setState(() => _future = null);
                  },
                ),
                border: const OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(
            child: _future == null
                ? Center(child: Text(loc.t('search')))
                : FutureBuilder<List<SearchHit>>(
                    future: _future,
                    builder: (context, snap) {
                      if (!snap.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final hits = snap.data!;
                      if (hits.isEmpty) {
                        return Center(child: Text(loc.t('noVerse')));
                      }
                      return ListView.builder(
                        itemCount: hits.length,
                        itemBuilder: (context, i) {
                          final h = hits[i];
                          final ref = VerseRef(h.bookId, h.chapter, h.verse);
                          return ListTile(
                            leading: CircleAvatar(
                              child: Text(widget.settings.trilingual
                                  ? h.lang.code.toUpperCase()
                                  : '${h.verse}'),
                            ),
                            title: Text(repo.displayRef(lang, ref)),
                            subtitle: Text(h.text,
                                maxLines: 2, overflow: TextOverflow.ellipsis),
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ReaderScreen(
                                    settings: widget.settings,
                                    bookId: h.bookId,
                                    chapter: h.chapter,
                                    initialVerse: h.verse),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
