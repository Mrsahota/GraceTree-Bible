import 'package:flutter/material.dart';

import '../data/bible_repository.dart';
import '../l10n/app_localizations.dart';
import '../models/bible.dart';
import '../state/app_settings.dart';
import '../themes/ocean_glass_theme.dart';
import '../widgets/glass_card.dart';
import '../widgets/ocean_glass_scaffold.dart';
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
    final isDark = widget.settings.darkMode;
    final anim = widget.settings.animations;
    final primaryAccent = isDark
        ? OceanGlassTheme.darkPrimaryAccent
        : OceanGlassTheme.lightPrimaryAccent;
    final primaryText = isDark
        ? OceanGlassTheme.darkPrimaryText
        : OceanGlassTheme.lightPrimaryText;
    final secondaryText = isDark
        ? OceanGlassTheme.darkSecondaryText
        : OceanGlassTheme.lightSecondaryText;

    return OceanGlassScaffold(
      animationsEnabled: anim,
      isDark: isDark,
      appBar: AppBar(
        title: Text(loc.t3('search'),
            style: TextStyle(color: primaryText, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: primaryAccent),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 100, 16, 12),
            child: GlassCard(
              animationsEnabled: anim,
              isDark: isDark,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: TextField(
                controller: _ctrl,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _doSearch(),
                style: TextStyle(color: primaryText),
                decoration: InputDecoration(
                  hintText: loc.t('search'),
                  hintStyle: TextStyle(color: secondaryText),
                  prefixIcon: Icon(Icons.search, color: primaryAccent),
                  suffixIcon: IconButton(
                    icon: Icon(Icons.clear, color: secondaryText),
                    onPressed: () {
                      _ctrl.clear();
                      setState(() => _future = null);
                    },
                  ),
                  border: InputBorder.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: _future == null
                ? Center(
                    child: Text(loc.t('search'),
                        style: TextStyle(color: secondaryText)))
                : FutureBuilder<List<SearchHit>>(
                    future: _future,
                    builder: (context, snap) {
                      if (!snap.hasData) {
                        return Center(
                            child: CircularProgressIndicator(
                                color: primaryAccent));
                      }
                      final hits = snap.data!;
                      if (hits.isEmpty) {
                        return Center(
                            child: Text(loc.t('noVerse'),
                                style: TextStyle(color: secondaryText)));
                      }
                      return ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        itemCount: hits.length,
                        itemBuilder: (context, i) {
                          final h = hits[i];
                          final ref = VerseRef(h.bookId, h.chapter, h.verse);
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: GlassCard(
                              animationsEnabled: anim,
                              isDark: isDark,
                              padding: EdgeInsets.zero,
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor:
                                      primaryAccent.withValues(alpha: 0.2),
                                  child: Text(
                                      widget.settings.trilingual
                                          ? h.lang.code.toUpperCase()
                                          : '${h.verse}',
                                      style: TextStyle(
                                          fontSize: 11, color: primaryAccent)),
                                ),
                                title: Text(repo.displayRef(lang, ref),
                                    style: TextStyle(
                                        color: primaryText,
                                        fontWeight: FontWeight.bold)),
                                subtitle: Text(h.text,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(color: secondaryText)),
                                trailing: Icon(Icons.chevron_right,
                                    color: primaryAccent),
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
