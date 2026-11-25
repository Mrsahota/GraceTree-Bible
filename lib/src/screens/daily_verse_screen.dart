import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../audio/audio_bible.dart';
import '../data/bible_repository.dart';
import '../data/content_repository.dart';
import '../l10n/app_localizations.dart';
import '../models/bible.dart';
import '../state/app_settings.dart';
import 'reader_screen.dart';

/// Daily verse in all languages + the 30-day rotation list.
class DailyVerseScreen extends StatefulWidget {
  final AppSettings settings;

  const DailyVerseScreen({super.key, required this.settings});

  @override
  State<DailyVerseScreen> createState() => _DailyVerseScreenState();
}

class _DailyVerseScreenState extends State<DailyVerseScreen> {
  Future<Map<String, String>>? _allFuture;
  Future<Map<AppLanguage, String>>? _triFuture;
  AppLanguage? _loadedFor;

  void _load(AppLanguage lang) {
    if (_loadedFor == lang && _allFuture != null) return;
    _loadedFor = lang;
    final repo = BibleRepository.instance;
    final refs = ContentRepository.instance.dailyVerses;
    _allFuture = () async {
      final t = await repo.text(lang);
      final map = <String, String>{};
      for (final key in refs) {
        final r = VerseRef.fromKey(key);
        map[key] = t.verse(r.book, r.chapter, r.verse) ?? '';
      }
      return map;
    }();
    final daily = ContentRepository.instance.dailyFor(DateTime.now());
    _triFuture = () async {
      final m = <AppLanguage, String>{};
      for (final l in AppLanguage.values) {
        m[l] = await repo.verse(l, daily.book, daily.chapter, daily.verse) ?? '';
      }
      return m;
    }();
  }

  @override
  Widget build(BuildContext context) {
    final loc = LocalizationScope.of(context);
    final lang = widget.settings.language;
    _load(lang); // memoized per language; safe during build
    final repo = BibleRepository.instance;
    final today = ContentRepository.instance.dailyFor(DateTime.now());

    return Scaffold(
      appBar: AppBar(title: Text(loc.t3('dailyVerse'))),
      body: FutureBuilder<Map<String, String>>(
        future: _allFuture,
        builder: (context, snap) {
          if (!snap.hasData) {
            return Center(
                child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 10),
                Text(loc.t('loadingBible')),
              ],
            ));
          }
          final texts = snap.data!;
          final todayText = texts[today.key] ?? '';
          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Icon(Icons.wb_sunny,
                            color: Theme.of(context).colorScheme.primary),
                        const SizedBox(width: 8),
                        Text(loc.t('dailyVerseOf'),
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold)),
                      ]),
                      const SizedBox(height: 10),
                      Text(todayText,
                          style: Theme.of(context)
                              .textTheme
                              .bodyLarge
                              ?.copyWith(height: 1.5, fontSize: 20)),
                      if (widget.settings.trilingual)
                        FutureBuilder<Map<AppLanguage, String>>(
                          future: _triFuture,
                          builder: (context, ts) {
                            if (!ts.hasData) return const SizedBox.shrink();
                            final m = ts.data!;
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: AppLanguage.values
                                  .where((l) => l != lang)
                                  .map((l) => Padding(
                                        padding: const EdgeInsets.only(top: 6),
                                        child: Text(
                                          '${l.nativeName}: ${m[l] ?? ''}',
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium
                                              ?.copyWith(
                                                height: 1.4,
                                                color: Theme.of(context)
                                                    .colorScheme
                                                    .onSurface
                                                    .withValues(alpha: 0.75),
                                              ),
                                        ),
                                      ))
                                  .toList(),
                            );
                          },
                        ),
                      const SizedBox(height: 8),
                      Text(repo.displayRef(lang, today),
                          style: TextStyle(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      Wrap(spacing: 8, children: [
                        ElevatedButton.icon(
                          icon: const Icon(Icons.menu_book),
                          label: Text(loc.t('readInContext')),
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ReaderScreen(
                                  settings: widget.settings,
                                  bookId: today.book,
                                  chapter: today.chapter),
                            ),
                          ),
                        ),
                        OutlinedButton.icon(
                          icon: const Icon(Icons.copy),
                          label: Text(loc.t('copyVerse')),
                          onPressed: () {
                            Clipboard.setData(ClipboardData(
                                text:
                                    '${repo.displayRef(lang, today)} — $todayText'));
                            ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(loc.t('copied'))));
                          },
                        ),
                        OutlinedButton.icon(
                          icon: const Icon(Icons.play_arrow),
                          label: Text(loc.t('playVerse')),
                          onPressed: () {
                            final audio = AudioBibleService.instance;
                            audio.setLanguage(lang).then((ok) {
                              if (!ok && mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                        content: Text(
                                            loc.t('voiceNotAvailable'))));
                              }
                              audio.speak(
                                  '${repo.displayRef(lang, today)}. $todayText');
                            });
                          },
                        ),
                      ]),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              ...ContentRepository.instance.dailyVerses.map((key) {
                final r = VerseRef.fromKey(key);
                final isToday = key == today.key;
                return Card(
                  color: isToday
                      ? Theme.of(context)
                          .colorScheme
                          .primaryContainer
                          .withValues(alpha: 0.6)
                      : null,
                  child: ListTile(
                    leading: const Icon(Icons.format_quote),
                    title: Text(texts[key] ?? '…',
                        maxLines: 2, overflow: TextOverflow.ellipsis),
                    subtitle: Text(repo.displayRef(lang, r)),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ReaderScreen(
                            settings: widget.settings,
                            bookId: r.book,
                            chapter: r.chapter),
                      ),
                    ),
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}
