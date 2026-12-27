import 'package:flutter/material.dart';

import '../data/bible_repository.dart';
import '../data/content_repository.dart';
import '../l10n/app_localizations.dart';
import '../models/bible.dart';
import '../state/app_settings.dart';
import '../themes/ocean_glass_theme.dart';
import '../widgets/glass_card.dart';
import '../widgets/ocean_glass_scaffold.dart';
import 'reader_screen.dart';

/// Book picker: grid or list of FULL book names (in all 3 languages when
/// the "All 3 languages" mode is on), with search and OT/NT sections.
/// Selecting a book immediately shows the chapter grid in the same view.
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
  BibleBook? _selectedBook;

  @override
  Widget build(BuildContext context) {
    final loc = LocalizationScope.of(context);
    final lang = widget.settings.language;
    final isDark = widget.settings.darkMode;
    final anim = widget.settings.animations;
    final primaryAccent = isDark
        ? OceanGlassTheme.darkPrimaryAccent
        : OceanGlassTheme.lightPrimaryAccent;
    final primaryText = isDark
        ? OceanGlassTheme.darkPrimaryText
        : OceanGlassTheme.lightSecondaryText;

    final books = BibleRepository.instance.books
        .where((b) => b.testament == (_tab == 0 ? 'OT' : 'NT'))
        .where((b) {
      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      return b.nameIn(lang).toLowerCase().contains(q) ||
          b.abbrIn(lang).toLowerCase().contains(q) ||
          b.nameIn(AppLanguage.en).toLowerCase().contains(q);
    }).toList();

    return OceanGlassScaffold(
      animationsEnabled: anim,
      isDark: isDark,
      appBar: AppBar(
        title: Text(_selectedBook?.nameIn(lang) ?? loc.t('books'),
            style: TextStyle(color: isDark ? Colors.white : Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: primaryAccent),
        actions: [
          if (_selectedBook == null) ...[
            IconButton(
              tooltip: loc.t('search'),
              icon: Icon(Icons.search, color: primaryAccent),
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
              icon: Icon(_grid ? Icons.view_list : Icons.grid_view,
                  color: primaryAccent),
              onPressed: () => setState(() => _grid = !_grid),
            ),
          ] else
            IconButton(
              tooltip: loc.t('backToBooks'),
              icon: Icon(Icons.close, color: primaryAccent),
              onPressed: () => setState(() => _selectedBook = null),
            ),
        ],
      ),
      body: Column(
        children: [
          if (_selectedBook == null) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: SegmentedButton<int>(
                style: SegmentedButton.styleFrom(
                  side: BorderSide(color: primaryAccent.withValues(alpha: 0.5)),
                  selectedForegroundColor: isDark ? Colors.white : Colors.white,
                  selectedBackgroundColor: primaryAccent,
                ),
                segments: [
                  ButtonSegment(
                    value: 0,
                    label: Text(loc.t('oldTestament'),
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                  ButtonSegment(
                    value: 1,
                    label: Text(loc.t('newTestament'),
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
                selected: {_tab},
                onSelectionChanged: (s) => setState(() => _tab = s.first),
              ),
            ),
            if (_query.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Chip(
                  label: Text(_query, style: TextStyle(color: isDark ? Colors.white : Colors.black)),
                  backgroundColor: primaryAccent.withValues(alpha: 0.2),
                  onDeleted: () => setState(() => _query = ''),
                ),
              ),
            Expanded(
              child: _grid
                  ? _buildGrid(context, books, lang, isDark, anim, primaryText)
                  : _buildList(context, books, lang, isDark, anim, primaryText,
                      primaryAccent),
            ),
          ] else
            Expanded(
              child: _buildChaptersView(context, _selectedBook!, lang, isDark, anim, primaryAccent, primaryText),
            ),
        ],
      ),
    );
  }

  Widget _buildChaptersView(BuildContext context, BibleBook book, AppLanguage lang,
      bool isDark, bool anim, Color primaryAccent, Color primaryText) {
    final loc = LocalizationScope.of(context);
    final bookNote = ContentRepository.instance.bookNote(book.id)?.inLang(lang);

    return Column(
      mainAxisSize: MainAxisSize.max,
      children: [
        if (bookNote != null)
          Padding(
            padding: const EdgeInsets.all(12),
            child: GlassCard(
              animationsEnabled: anim,
              isDark: isDark,
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Icon(Icons.menu_book,
                        color: primaryAccent),
                    const SizedBox(width: 8),
                    Text(loc.t('studyNote'),
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(color: isDark ? Colors.white : Colors.black, fontWeight: FontWeight.bold)),
                  ]),
                  const SizedBox(height: 6),
                  Text(bookNote,
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: isDark ? Colors.white70 : Colors.black87, height: 1.45)),
                ],
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Text(
            '${book.chapterCount} ${loc.t('chapters')}',
            style: TextStyle(
                color: isDark ? Colors.white70 : Colors.black54,
                fontSize: 14),
          ),
        ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(10),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 5,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 1.0,
            ),
            itemCount: book.chapterCount,
            itemBuilder: (context, i) {
              final ch = i + 1;
              return GlassCard(
                animationsEnabled: anim,
                isDark: isDark,
                padding: EdgeInsets.zero,
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    widget.settings.setLastRead(book.id, ch);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ReaderScreen(
                            settings: widget.settings,
                            bookId: book.id,
                            chapter: ch),
                      ),
                    );
                  },
                  child: Center(
                    child: Text('$ch',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(color: isDark ? Colors.white : Colors.black, fontWeight: FontWeight.bold)),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildGrid(BuildContext context, List<BibleBook> books,
      AppLanguage lang, bool isDark, bool anim, Color primaryText) {
    final trilingual = widget.settings.trilingual;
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

        return GlassCard(
          animationsEnabled: anim,
          isDark: isDark,
          padding: const EdgeInsets.all(8),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => setState(() => _selectedBook = b),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    b.abbrIn(lang),
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: isDark ? OceanGlassTheme.darkPrimaryAccent : OceanGlassTheme.lightPrimaryAccent,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ...List.generate(langCount, (j) {
                        final l = trilingual ? AppLanguage.values[j] : lang;
                        return FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            b.nameIn(l),
                            softWrap: true,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: l == AppLanguage.hi || l == AppLanguage.pa
                                  ? 13
                                  : 12,
                              color: isDark ? Colors.white : Colors.black,
                              fontFamily: l == AppLanguage.hi ||
                                      l == AppLanguage.pa
                                  ? 'GT Devanagari Sans'
                                  : null,
                            ),
                          ),
                        );
                      }),
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '${b.chapterCount} ${LocalizationScope.of(context).t('chapters')}',
                          style: TextStyle(
                            fontSize: trilingual &&
                                    (lang == AppLanguage.hi ||
                                        lang == AppLanguage.pa)
                                ? 11
                                : 10,
                            color: isDark ? Colors.white70 : Colors.black54,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildList(BuildContext context, List<BibleBook> books,
      AppLanguage lang, bool isDark, bool anim, Color primaryText, Color primaryAccent) {
    return ListView.builder(
      itemCount: books.length,
      itemBuilder: (context, i) {
        final b = books[i];
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          child: GlassCard(
            animationsEnabled: anim,
            isDark: isDark,
            padding: EdgeInsets.zero,
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: primaryAccent.withValues(alpha: 0.2),
                child: Text(b.abbrIn(lang),
                    style: TextStyle(fontSize: 11, color: primaryAccent)),
              ),
              title: Text(
                  widget.settings.trilingual
                      ? '${b.nameIn(AppLanguage.en)} · ${b.nameIn(AppLanguage.hi)} · ${b.nameIn(AppLanguage.pa)}'
                      : b.nameIn(lang),
                  style: TextStyle(color: isDark ? Colors.white : Colors.black)),
              subtitle: Text(
                '${LocalizationScope.of(context).t(b.testament == 'OT' ? 'oldTestament' : 'newTestament')}  •  '
                '${b.chapterCount} ${LocalizationScope.of(context).t('chapters')}',
                style: TextStyle(
                    color: isDark ? Colors.white70 : Colors.black54),
              ),
              trailing: Icon(Icons.chevron_right, color: primaryAccent),
              onTap: () => setState(() => _selectedBook = b),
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
  ThemeData appBarTheme(BuildContext context) {
    final isDark = settings.darkMode;
    return Theme.of(context).copyWith(
      scaffoldBackgroundColor: isDark ? OceanGlassTheme.darkBgStart : OceanGlassTheme.lightBgStart,
      appBarTheme: AppBarTheme(
        backgroundColor: isDark ? OceanGlassTheme.darkBgStart : OceanGlassTheme.lightBgStart,
        elevation: 0,
        iconTheme: IconThemeData(
            color: isDark ? OceanGlassTheme.darkPrimaryAccent : OceanGlassTheme.lightPrimaryAccent),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: InputBorder.none,
      ),
    );
  }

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
    final isDark = settings.darkMode;
    final primaryAccent = isDark ? OceanGlassTheme.darkPrimaryAccent : OceanGlassTheme.lightPrimaryAccent;
    final q = query.toLowerCase();
    final books = BibleRepository.instance.books.where((b) {
      if (q.isEmpty) return true;
      return b.nameIn(lang).toLowerCase().contains(q) ||
          b.abbrIn(lang).toLowerCase().contains(q) ||
          b.nameIn(AppLanguage.en).toLowerCase().contains(q);
    }).toList();

    return Container(
      decoration: BoxDecoration(gradient: OceanGlassTheme.getGradient(isDark)),
      child: ListView.builder(
        itemCount: books.length,
        itemBuilder: (context, i) {
          final b = books[i];
          return ListTile(
            leading: CircleAvatar(
              backgroundColor: primaryAccent.withValues(alpha: 0.2),
              child: Text(b.abbrIn(lang),
                  style: TextStyle(fontSize: 11, color: primaryAccent)),
            ),
            title: Text(b.nameIn(lang), style: TextStyle(color: isDark ? Colors.white : Colors.black)),
            subtitle: Text(
              '${LocalizationScope.of(context).t(b.testament == 'OT' ? 'oldTestament' : 'newTestament')}  •  '
              '${b.chapterCount} ${LocalizationScope.of(context).t('chapters')}',
              style: TextStyle(color: isDark ? Colors.white70 : Colors.black54),
            ),
            trailing: Icon(Icons.chevron_right, color: primaryAccent),
            onTap: () {
              // Navigate directly to reader
              settings.setLastRead(b.id, 1);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ReaderScreen(
                      settings: settings, bookId: b.id, chapter: 1),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
