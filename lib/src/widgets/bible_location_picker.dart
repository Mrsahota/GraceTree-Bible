import 'dart:async';

import 'package:flutter/material.dart';

import '../data/bible_repository.dart';
import '../l10n/app_localizations.dart';
import '../models/bible.dart';
import '../state/app_settings.dart';

/// One book/chapter/verse selector presented as a three-tab bottom sheet.
Future<VerseRef?> showBibleLocationPicker(
  BuildContext context, {
  required AppSettings settings,
  required String initialBookId,
  required int initialChapter,
}) {
  return showModalBottomSheet<VerseRef>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => FractionallySizedBox(
      heightFactor: 0.92,
      child: _BibleLocationPicker(
        settings: settings,
        initialBookId: initialBookId,
        initialChapter: initialChapter,
      ),
    ),
  );
}

class _BibleLocationPicker extends StatefulWidget {
  final AppSettings settings;
  final String initialBookId;
  final int initialChapter;

  const _BibleLocationPicker({
    required this.settings,
    required this.initialBookId,
    required this.initialChapter,
  });

  @override
  State<_BibleLocationPicker> createState() => _BibleLocationPickerState();
}

class _BibleLocationPickerState extends State<_BibleLocationPicker>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  late String _bookId;
  late int _chapter;
  List<String> _verses = const [];
  bool _loadingVerses = true;
  int _loadGeneration = 0;

  AppSettings get settings => widget.settings;
  AppLanguage get language => settings.language;
  BibleBook get _book => BibleRepository.instance.book(_bookId);

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
    _bookId = BibleRepository.instance.books.any((b) => b.id == widget.initialBookId)
        ? widget.initialBookId
        : BibleRepository.instance.books.first.id;
    _chapter = widget.initialChapter.clamp(1, _book.chapterCount).toInt();
    unawaited(_loadVerses());
  }

  @override
  void dispose() {
    _loadGeneration++;
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _loadVerses() async {
    final generation = ++_loadGeneration;
    try {
      final verses = await BibleRepository.instance
          .chapter(language, _bookId, _chapter);
      if (!mounted || generation != _loadGeneration) return;
      setState(() {
        _verses = verses;
        _loadingVerses = false;
      });
    } catch (_) {
      if (!mounted || generation != _loadGeneration) return;
      setState(() {
        _verses = const [];
        _loadingVerses = false;
      });
    }
  }

  void _selectBook(BibleBook book) {
    setState(() {
      _bookId = book.id;
      _chapter = 1;
      _verses = const [];
      _loadingVerses = true;
    });
    _tabs.animateTo(1);
    unawaited(_loadVerses());
  }

  void _selectChapter(int chapter) {
    setState(() {
      _chapter = chapter;
      _verses = const [];
      _loadingVerses = true;
    });
    _tabs.animateTo(2);
    unawaited(_loadVerses());
  }

  void _selectVerse(int verse) {
    Navigator.of(context).pop(VerseRef(_bookId, _chapter, verse));
  }

  int _columnsFor(double width) {
    if (width >= 650) return 6;
    if (width >= 430) return 5;
    return 4;
  }

  Widget _bookGrid(BuildContext context, AppLocalizations loc) {
    final books = BibleRepository.instance.books;
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = _columnsFor(constraints.maxWidth);
        Widget section(String testament, String title) {
          final items = books.where((book) => book.testament == testament).toList();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
                child: Text(title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        )),
              ),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 1.25,
                ),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final book = items[index];
                  final selected = book.id == _bookId;
                  return Card(
                    color: selected
                        ? Theme.of(context).colorScheme.primaryContainer
                        : null,
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => _selectBook(book),
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(4),
                          child: Text(
                            book.nameIn(language),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                                  fontWeight: selected
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          );
        }

        return ListView(
          children: [
            section('OT', loc.t('oldTestament')),
            section('NT', loc.t('newTestament')),
            const SizedBox(height: 12),
          ],
        );
      },
    );
  }

  Widget _numberGrid({required int count, required int selected, required ValueChanged<int> onTap}) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = _columnsFor(constraints.maxWidth);
        return GridView.builder(
          padding: const EdgeInsets.all(12),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 1.35,
          ),
          itemCount: count,
          itemBuilder: (context, index) {
            final number = index + 1;
            final isSelected = number == selected;
            return Card(
              color: isSelected
                  ? Theme.of(context).colorScheme.primaryContainer
                  : null,
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => onTap(number),
                child: Center(
                  child: Text(
                    '$number',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = LocalizationScope.of(context);
    final title = '${_book.nameIn(language)} · ${loc.t('chapter')} $_chapter';
    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          const SizedBox(height: 10),
          Container(
            width: 38,
            height: 4,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 8, 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          )),
                ),
                IconButton(
                  tooltip: loc.t('cancel'),
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
          TabBar(
            controller: _tabs,
            tabs: [
              Tab(text: loc.t('book')),
              Tab(text: loc.t('chapter')),
              Tab(text: loc.t('verse')),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabs,
              children: [
                _bookGrid(context, loc),
                _numberGrid(
                  count: _book.chapterCount,
                  selected: _chapter,
                  onTap: _selectChapter,
                ),
                _loadingVerses
                    ? const Center(child: CircularProgressIndicator())
                    : _verses.isEmpty
                        ? Center(child: Text(loc.t('invalidVerse')))
                        : _numberGrid(
                            count: _verses.length,
                            selected: 0,
                            onTap: _selectVerse,
                          ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
