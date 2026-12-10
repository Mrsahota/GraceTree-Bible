import 'package:flutter/material.dart';

import '../data/bible_repository.dart';
import '../data/content_repository.dart';
import '../l10n/app_localizations.dart';
import '../models/bible.dart';
import '../state/app_settings.dart';
import '../widgets/bible_location_picker.dart';
import 'reader_screen.dart';

/// Chapter picker for one book: grid of chapter numbers + the book's study
/// note, all in the current language.
class ChaptersScreen extends StatefulWidget {
  final AppSettings settings;
  final String bookId;

  const ChaptersScreen(
      {super.key, required this.settings, required this.bookId});

  @override
  State<ChaptersScreen> createState() => _ChaptersScreenState();
}

class _ChaptersScreenState extends State<ChaptersScreen> {
  AppSettings get settings => widget.settings;

  @override
  Widget build(BuildContext context) {
    final loc = LocalizationScope.of(context);
    final lang = settings.language;
    final book = BibleRepository.instance.book(widget.bookId);
    final bookNote =
        ContentRepository.instance.bookNote(widget.bookId)?.inLang(lang);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.settings.trilingual
            ? '${book.nameIn(AppLanguage.en)} · ${book.nameIn(AppLanguage.hi)} · ${book.nameIn(AppLanguage.pa)}'
            : book.nameIn(lang)),
        actions: [
          IconButton(
            tooltip: loc.t('selectBook'),
            icon: const Icon(Icons.menu_book),
            onPressed: _openBibleLocationPicker,
          ),
        ]),
      body: CustomScrollView(
        slivers: [
          if (bookNote != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Icon(Icons.menu_book,
                              color: Theme.of(context).colorScheme.primary),
                          const SizedBox(width: 8),
                          Text(loc.t('studyNote'),
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.bold)),
                        ]),
                        const SizedBox(height: 6),
                        Text(bookNote,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(height: 1.45)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          SliverPadding(
            padding: const EdgeInsets.all(10),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 5,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, i) {
                  final ch = i + 1;
                  return Card(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () {
                        settings.setLastRead(widget.bookId, ch);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ReaderScreen(
                                settings: settings,
                                bookId: widget.bookId,
                                chapter: ch),
                          ),
                        );
                      },
                      child: Center(
                        child: Text('$ch',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold)),
                      ),
                    ),
                  );
                },
                childCount: book.chapterCount,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openBibleLocationPicker() async {
    final selected = await showBibleLocationPicker(
      context,
      settings: settings,
      initialBookId: widget.bookId,
      initialChapter: 1,
    );
    if (selected == null || !mounted) return;

    settings.setLastRead(selected.book, selected.chapter);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ReaderScreen(
          settings: settings,
          bookId: selected.book,
          chapter: selected.chapter,
          initialVerse: selected.verse,
        ),
      ),
    );
  }
}
