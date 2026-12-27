import 'package:flutter/material.dart';

import '../data/bible_repository.dart';
import '../l10n/app_localizations.dart';
import '../models/bible.dart';
import '../state/app_settings.dart';
import '../themes/ocean_glass_theme.dart';
import '../widgets/glass_card.dart';
import '../widgets/ocean_glass_scaffold.dart';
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
        title: Text(loc.t3('bookmarks'),
            style: TextStyle(color: primaryText, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: primaryAccent),
      ),
      body: keys.isEmpty
          ? Center(
              child: Text(loc.t('emptyBookmarks'),
                  style: TextStyle(color: secondaryText, fontSize: 16)))
          : FutureBuilder(
              future: repo.text(lang),
              builder: (context, snap) {
                if (!snap.hasData) {
                  return Center(child: CircularProgressIndicator(color: primaryAccent));
                }
                final t = snap.data!;
                return ListView.builder(
                  padding: const EdgeInsets.only(top: 100, left: 12, right: 12, bottom: 30),
                  itemCount: keys.length,
                  itemBuilder: (context, i) {
                    final key = keys[i];
                    final r = VerseRef.fromKey(key);
                    final text = t.verse(r.book, r.chapter, r.verse) ?? '';
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: GlassCard(
                        animationsEnabled: anim,
                        isDark: isDark,
                        padding: EdgeInsets.zero,
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: primaryAccent.withValues(alpha: 0.2),
                            child: Icon(Icons.bookmark, color: primaryAccent),
                          ),
                          title: Text(repo.displayRef(lang, r),
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: primaryText)),
                          subtitle: Text(text,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: secondaryText)),
                          trailing: IconButton(
                            icon: Icon(Icons.bookmark_remove, color: primaryAccent),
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
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
