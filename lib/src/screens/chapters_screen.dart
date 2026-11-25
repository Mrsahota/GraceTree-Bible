import 'package:flutter/material.dart';

import '../data/bible_repository.dart';
import '../data/content_repository.dart';
import '../l10n/app_localizations.dart';
import '../state/app_settings.dart';
import 'reader_screen.dart';

/// Chapter picker for one book: grid of chapter numbers + the book's study
/// note, all in the current language.
class ChaptersScreen extends StatelessWidget {
  final AppSettings settings;
  final String bookId;

  const ChaptersScreen(
      {super.key, required this.settings, required this.bookId});

  @override
  Widget build(BuildContext context) {
    final loc = LocalizationScope.of(context);
    final lang = settings.language;
    final book = BibleRepository.instance.book(bookId);
    final bookNote = ContentRepository.instance.bookNote(bookId)?.inLang(lang);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.settings.trilingual
            ? '${book.nameIn(AppLanguage.en)} · ${book.nameIn(AppLanguage.hi)} · ${book.nameIn(AppLanguage.pa)}'
            : book.nameIn(lang))),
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
                        settings.setLastRead(bookId, ch);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ReaderScreen(
                                settings: settings,
                                bookId: bookId,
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
}
