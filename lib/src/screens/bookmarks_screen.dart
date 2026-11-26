import 'package:flutter/material.dart';

import '../data/bible_repository.dart';
import '../l10n/app_localizations.dart';
import '../models/bible.dart';
import '../state/app_settings.dart';
import 'reader_screen.dart';

/// Saved bookmarked verses (favourites) with quick jump into the reader.
class BookmarksScreen extends StatefulWidget {
  final AppSettings settings;

  const BookmarksScreen({super.key, required this.settings});

  @override
  State<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends State<BookmarksScreen> {
  @override
  Widget build(BuildContext context) {
    final loc = LocalizationScope.of(context);
    final lang = widget.settings.language;
    final repo = BibleRepository.instance;
    final keys = widget.settings.bookmarks.toList()..sort();

    return Scaffold(
      appBar: AppBar(title: Text(loc.t3('bookmarks'))),
      body: keys.isEmpty
          ? Center(child: Text(loc.t('emptyBookmarks')))
          : FutureBuilder(
              future: repo.text(lang),
              builder: (context, snap) {
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final t = snap.data!;
                return ListView.builder(
                  padding: const EdgeInsets.all(10),
                  itemCount: keys.length,
                  itemBuilder: (context, i) {
                    final key = keys[i];
                    final r = VerseRef.fromKey(key);
                    final text = t.verse(r.book, r.chapter, r.verse) ?? '';
                    return Card(
                      child: ListTile(
                        leading: const CircleAvatar(
                            child: Icon(Icons.bookmark)),
                        title: Text(repo.displayRef(lang, r),
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(text,
                            maxLines: 2, overflow: TextOverflow.ellipsis),
                        trailing: IconButton(
                          icon: const Icon(Icons.bookmark_remove),
                          onPressed: () {
                            widget.settings.toggleBookmark(key);
                            setState(() {});
                          },
                        ),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ReaderScreen(
                                settings: widget.settings,
                                bookId: r.book,
                                chapter: r.chapter,
                                initialVerse: r.verse),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
