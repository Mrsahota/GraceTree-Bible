import 'package:flutter/material.dart';

import '../data/bible_repository.dart';
import '../l10n/app_localizations.dart';
import '../models/bible.dart';
import '../state/app_settings.dart';
import '../themes/app_theme.dart';
import '../themes/verse_fonts.dart';
import 'chapters_screen.dart';

/// Book picker: grid or list of FULL book names (in all 3 languages when
/// the "All 3 languages" mode is on), with search and OT/NT sections.
class BooksScreen extends StatefulWidget {
  final AppSettings settings;

  const BooksScreen({super.key, required this.settings});

  @override
  State<BooksScreen> createState() => _BooksScreenState();
}

class _BooksScreenState extends State<BooksScreen> {
  bool _grid = true;
  String _query = '';
  int _tab = 0; // 0 = OT, 1 = NT

  @override
  Widget build(BuildContext context) {
    final loc = LocalizationScope.of(context);
    final lang = widget.settings.language;
    final books = BibleRepository.instance.books
        .where((b) => b.testament == (_tab == 0 ? 'OT' : 'NT'))
        .where((b) {
          if (_query.isEmpty) return true;
          final q = _query.toLowerCase();
          return b.nameIn(lang).toLowerCase().contains(q) ||
              b.abbrIn(lang).toLowerCase().contains(q) ||
              b.nameIn(AppLanguage.en).toLowerCase().contains(q);
        })
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.t('books')),
        actions: [
          IconButton(
            tooltip: loc.t('search'),
            icon: const Icon(Icons.search),
            onPressed: () async {
              final q = await showSearch<String>(
                context: context,
                delegate: _BookSearchDelegate(widget.settings),
              );
              if (q != null) setState(() => _query = q);
            },
          ),
          IconButton(
            tooltip: _grid ? loc.t('listView') : loc.t('gridView'),
            icon: Icon(_grid ? Icons.view_list : Icons.grid_view),
            onPressed: () => setState(() => _grid = !_grid),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: SegmentedButton<int>(
              segments: [
                ButtonSegment(value: 0, label: Text(loc.t('oldTestament'))),
                ButtonSegment(value: 1, label: Text(loc.t('newTestament'))),
              ],
              selected: {_tab},
              onSelectionChanged: (s) => setState(() => _tab = s.first),
            ),
          ),
          if (_query.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Chip(
                label: Text('"$_query"'),
                onDeleted: () => setState(() => _query = ''),
              ),
            ),
          Expanded(
            child: _grid ? _buildGrid(context, books, lang) : _buildList(context, books, lang),
          ),
        ],
      ),
    );
  }

  Widget _buildGrid(
      BuildContext context, List<BibleBook> books, AppLanguage lang) {
    final trilingual = widget.settings.trilingual;
    final themeDef = themeById(widget.settings.themeId);
    final brightness = widget.settings.darkMode ? Brightness.dark : Brightness.light;
    final scheme = ColorScheme.fromSeed(seedColor: themeDef.seed, brightness: brightness);
    final otColor = scheme.primary;
    final ntColor = scheme.tertiary;
    final langCount = trilingual ? AppLanguage.values.length : 1;

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 200,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.0,
      ),
      itemCount: books.length,
      itemBuilder: (context, i) {
        final b = books[i];
        final isOT = b.testament == 'OT';
        final testamentColor = isOT ? otColor : ntColor;
        final cardColor =
            isOT ? otColor.withValues(alpha: 0.12) : ntColor.withValues(alpha: 0.12);

        return Card(
          elevation: 1,
          margin: EdgeInsets.zero,
          color: cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    ChaptersScreen(settings: widget.settings, bookId: b.id),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: testamentColor.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      b.abbrIn(lang),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: testamentColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ...List.generate(langCount, (j) {
                          final l = trilingual ? AppLanguage.values[j] : lang;
                          final isIndicL = l == AppLanguage.hi || l == AppLanguage.pa;
                          return FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              b.nameIn(l),
                              maxLines: 1,
                              softWrap: false,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                fontFamily: isIndicL ? 'GT Devanagari Sans' : null,
                              ),
                            ),
                          );
                        }),
                        const SizedBox(height: 1),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            '${b.chapterCount} ${LocalizationScope.of(context).t('chapters')}',
                            style: TextStyle(
                              fontSize: 9,
                              color: testamentColor.withValues(alpha: 0.8),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildList(
      BuildContext context, List<BibleBook> books, AppLanguage lang) {
    final themeDef = themeById(widget.settings.themeId);
    final brightness = widget.settings.darkMode ? Brightness.dark : Brightness.light;
    final scheme = ColorScheme.fromSeed(seedColor: themeDef.seed, brightness: brightness);
    final otColor = scheme.primary;
    final ntColor = scheme.tertiary;
    return ListView.builder(
      itemCount: books.length,
      itemBuilder: (context, i) {
        final b = books[i];
        final isOT = b.testament == 'OT';
        final cardColor = isOT ? otColor.withValues(alpha: 0.12) : ntColor.withValues(alpha: 0.12);
        final testamentColor = isOT ? otColor : ntColor;
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          color: cardColor,
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: testamentColor.withValues(alpha: 0.2),
              child: Text(b.abbrIn(lang),
                  style: TextStyle(fontSize: 11, color: testamentColor)),
            ),
            title: Text(widget.settings.trilingual
                ? '${b.nameIn(AppLanguage.en)} · ${b.nameIn(AppLanguage.hi)} · ${b.nameIn(AppLanguage.pa)}'
                : b.nameIn(lang)),
            subtitle: Text(
              '${LocalizationScope.of(context).t(b.testament == 'OT' ? 'oldTestament' : 'newTestament')}  •  '
              '${b.chapterCount} ${LocalizationScope.of(context).t('chapters')}',
              style: TextStyle(color: testamentColor.withValues(alpha: 0.8)),
            ),
            trailing: Icon(Icons.chevron_right, color: testamentColor),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ChaptersScreen(
                    settings: widget.settings, bookId: b.id),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _BookSearchDelegate extends SearchDelegate<String> {
  final AppSettings settings;

  _BookSearchDelegate(this.settings);

  @override
  List<Widget> buildActions(BuildContext context) => [
        IconButton(
            icon: const Icon(Icons.clear), onPressed: () => query = '')
      ];

  @override
  Widget buildLeading(BuildContext context) => IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () => close(context, ''),
      );

  @override
  Widget buildResults(BuildContext context) => _results(context);

  @override
  Widget buildSuggestions(BuildContext context) => _results(context);

  Widget _results(BuildContext context) {
    final lang = settings.language;
    final q = query.toLowerCase();
    final books = BibleRepository.instance.books.where((b) {
      if (q.isEmpty) return true;
      return b.nameIn(lang).toLowerCase().contains(q) ||
          b.abbrIn(lang).toLowerCase().contains(q) ||
          b.nameIn(AppLanguage.en).toLowerCase().contains(q);
    }).toList();
    final themeDef = themeById(settings.themeId);
    final brightness = settings.darkMode ? Brightness.dark : Brightness.light;
    final scheme = ColorScheme.fromSeed(seedColor: themeDef.seed, brightness: brightness);
    final otColor = scheme.primary;
    final ntColor = scheme.tertiary;
    return ListView.builder(
      itemCount: books.length,
      itemBuilder: (context, i) {
        final b = books[i];
        final isOT = b.testament == 'OT';
        final testamentColor = isOT ? otColor : ntColor;
        return ListTile(
          leading: CircleAvatar(
            backgroundColor: testamentColor.withValues(alpha: 0.2),
            child: Text(b.abbrIn(lang),
                style: TextStyle(fontSize: 11, color: testamentColor)),
          ),
          title: Text(b.nameIn(lang)),
          subtitle: Text(
            '${LocalizationScope.of(context).t(b.testament == 'OT' ? 'oldTestament' : 'newTestament')}  •  '
            '${b.chapterCount} ${LocalizationScope.of(context).t('chapters')}',
            style: TextStyle(color: testamentColor.withValues(alpha: 0.8)),
          ),
          trailing: Icon(Icons.chevron_right, color: testamentColor),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    ChaptersScreen(settings: settings, bookId: b.id),
              ),
            );
          },
        );
      },
    );
  }
}
