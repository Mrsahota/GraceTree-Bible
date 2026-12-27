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

/// Study topics in all languages.
class TopicsScreen extends StatelessWidget {
  final AppSettings settings;

  const TopicsScreen({super.key, required this.settings});

  @override
  Widget build(BuildContext context) {
    final loc = LocalizationScope.of(context);
    final lang = settings.language;
    final topics = ContentRepository.instance.topics;
    final isDark = settings.darkMode;
    final anim = settings.animations;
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
        title: Text(loc.t3('topics'),
            style: TextStyle(color: primaryText, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: primaryAccent),
        actions: [
          IconButton(
            tooltip: loc.t('search'),
            icon: Icon(Icons.search, color: primaryAccent),
            onPressed: () => showSearch(
                context: context, delegate: _TopicSearchDelegate(settings)),
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.only(top: 100, left: 14, right: 14, bottom: 30),
        itemCount: topics.length,
        itemBuilder: (context, i) {
          final t = topics[i];
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: GlassCard(
              animationsEnabled: anim,
              isDark: isDark,
              padding: EdgeInsets.zero,
              child: ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                leading: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: primaryAccent.withValues(alpha: 0.15),
                    border: Border.all(color: primaryAccent.withValues(alpha: 0.3)),
                  ),
                  child: Center(
                    child: Text(
                      '${i + 1}',
                      style: TextStyle(
                        color: primaryAccent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                title: Text(
                  t.title.inLang(lang),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: primaryText,
                    fontSize: 16,
                  ),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 4.0),
                  child: Text(
                    t.body.inLang(lang),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: secondaryText, fontSize: 13, height: 1.4),
                  ),
                ),
                trailing: Icon(Icons.chevron_right, color: primaryAccent),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        TopicDetailScreen(settings: settings, topic: t),
                  ),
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
    return topics
        .where((t) => AppLanguage.values.any((l) =>
            t.title.inLang(l).toLowerCase().contains(q) ||
            t.body.inLang(l).toLowerCase().contains(q)))
        .toList();
  }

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
      inputDecorationTheme: InputDecorationTheme(
        hintStyle: TextStyle(
            color: isDark ? OceanGlassTheme.darkSecondaryText : OceanGlassTheme.lightSecondaryText),
        border: InputBorder.none,
      ),
    );
  }

  @override
  List<Widget> buildActions(BuildContext context) => [
        IconButton(
            icon: Icon(Icons.clear,
                color: settings.darkMode
                    ? OceanGlassTheme.darkPrimaryAccent
                    : OceanGlassTheme.lightPrimaryAccent),
            onPressed: () => query = '')
      ];

  @override
  Widget buildLeading(BuildContext context) => IconButton(
        icon: Icon(Icons.arrow_back,
            color: settings.darkMode
                ? OceanGlassTheme.darkPrimaryAccent
                : OceanGlassTheme.lightPrimaryAccent),
        onPressed: () => close(context, ''),
      );

  Widget _list(BuildContext context) {
    final lang = settings.language;
    final isDark = settings.darkMode;
    final anim = settings.animations;
    final primaryText = isDark ? OceanGlassTheme.darkPrimaryText : OceanGlassTheme.lightPrimaryText;
    final secondaryText = isDark ? OceanGlassTheme.darkSecondaryText : OceanGlassTheme.lightSecondaryText;
    final primaryAccent = isDark ? OceanGlassTheme.darkPrimaryAccent : OceanGlassTheme.lightPrimaryAccent;
    final items = _results();
    return Container(
      decoration: BoxDecoration(gradient: OceanGlassTheme.getGradient(isDark)),
      child: ListView.builder(
        padding: const EdgeInsets.all(14),
        itemCount: items.length,
        itemBuilder: (context, i) {
          final t = items[i];
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: GlassCard(
              animationsEnabled: anim,
              isDark: isDark,
              padding: EdgeInsets.zero,
              child: ListTile(
                leading: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: primaryAccent.withValues(alpha: 0.15),
                  ),
                  child: Icon(Icons.topic, color: primaryAccent, size: 20),
                ),
                title: Text(
                  settings.trilingual
                      ? AppLanguage.values.map((l) => t.title.inLang(l)).join(' | ')
                      : t.title.inLang(lang),
                  style: TextStyle(color: primaryText, fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  t.body.inLang(lang),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: secondaryText),
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          TopicDetailScreen(settings: settings, topic: t),
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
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
    final isDark = settings.darkMode;
    final anim = settings.animations;
    final primaryAccent = isDark
        ? OceanGlassTheme.darkPrimaryAccent
        : OceanGlassTheme.lightPrimaryAccent;
    final primaryText = isDark
        ? OceanGlassTheme.darkPrimaryText
        : OceanGlassTheme.lightPrimaryText;

    return OceanGlassScaffold(
      animationsEnabled: anim,
      isDark: isDark,
      appBar: AppBar(
        title: Text(topic.title.inLang(lang),
            style: TextStyle(color: primaryText, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: primaryAccent),
      ),
      body: ListView(
        padding: const EdgeInsets.only(top: 100, left: 14, right: 14, bottom: 30),
        children: [
          GlassCard(
            animationsEnabled: anim,
            isDark: isDark,
            padding: const EdgeInsets.all(18),
            child: Text(
              topic.body.inLang(lang),
              style: TextStyle(
                color: primaryText,
                height: 1.6,
                fontSize: 16,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            loc.t('verses'),
            style: TextStyle(
              color: primaryAccent,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: topic.verses.map((key) {
              final r = VerseRef.fromKey(key);
              return InkWell(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ReaderScreen(
                        settings: settings,
                        bookId: r.book,
                        chapter: r.chapter),
                  ),
                ),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: primaryAccent.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: primaryAccent.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Text(
                    repo.displayRef(lang, r),
                    style: TextStyle(
                      color: primaryAccent,
                      fontWeight: FontWeight.bold,
                    ),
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
