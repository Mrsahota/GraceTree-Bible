import 'package:flutter/material.dart';

import '../data/bible_repository.dart';
import '../data/content_repository.dart';
import '../l10n/app_localizations.dart';
import '../models/bible.dart';
import '../state/app_settings.dart';
import 'reader_screen.dart';

/// Study topics in all languages.
class TopicsScreen extends StatelessWidget {
  final AppSettings settings;

  const TopicsScreen({super.key, required this.settings});

  @override
  Widget build(BuildContext context) {
    final loc = LocalizationScope.of(context);
    final lang = settings.language;
    final topics = ContentRepository.instance.topics;

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.t3('topics')),
        actions: [
          IconButton(
            tooltip: loc.t('search'),
            icon: const Icon(Icons.search),
            onPressed: () => showSearch(
                context: context, delegate: _TopicSearchDelegate(settings)),
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(10),
        itemCount: topics.length,
        itemBuilder: (context, i) {
          final t = topics[i];
          return Card(
            child: ListTile(
              leading: CircleAvatar(child: Text('${i + 1}')),
              title: Text(t.title.inLang(lang),
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(
                t.body.inLang(lang),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => TopicDetailScreen(
                      settings: settings, topic: t),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _TopicSearchDelegate extends SearchDelegate<String> {
  final AppSettings settings;
  _TopicSearchDelegate(this.settings);

  List<StudyTopic> _results() {
    final q = query.trim().toLowerCase();
    final topics = ContentRepository.instance.topics;
    if (q.isEmpty) return topics;
    // search in ALL languages so Hindi/Punjabi/English queries all work
    return topics
        .where((t) => AppLanguage.values.any((l) =>
            t.title.inLang(l).toLowerCase().contains(q) ||
            t.body.inLang(l).toLowerCase().contains(q)))
        .toList();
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

  Widget _list(BuildContext context) {
    final lang = settings.language;
    final items = _results();
    return ListView.builder(
      itemCount: items.length,
      itemBuilder: (context, i) {
        final t = items[i];
        return ListTile(
          leading: const CircleAvatar(child: Icon(Icons.topic)),
          title: Text(settings.trilingual
              ? AppLanguage.values.map((l) => t.title.inLang(l)).join(' | ')
              : t.title.inLang(lang)),
          subtitle: Text(t.body.inLang(lang),
              maxLines: 2, overflow: TextOverflow.ellipsis),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    TopicDetailScreen(settings: settings, topic: t),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) => _list(context);

  @override
  Widget buildSuggestions(BuildContext context) => _list(context);
}

class TopicDetailScreen extends StatelessWidget {
  final AppSettings settings;
  final StudyTopic topic;

  const TopicDetailScreen(
      {super.key, required this.settings, required this.topic});

  @override
  Widget build(BuildContext context) {
    final loc = LocalizationScope.of(context);
    final lang = settings.language;
    final repo = BibleRepository.instance;

    return Scaffold(
      appBar: AppBar(title: Text(topic.title.inLang(lang))),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                topic.body.inLang(lang),
                style: Theme.of(context)
                    .textTheme
                    .bodyLarge
                    ?.copyWith(height: 1.6, fontSize: 17),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(loc.t('verses'),
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: topic.verses.map((key) {
              final r = VerseRef.fromKey(key);
              return ActionChip(
                label: Text(repo.displayRef(lang, r)),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ReaderScreen(
                        settings: settings,
                        bookId: r.book,
                        chapter: r.chapter),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
