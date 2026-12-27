import 'package:flutter/material.dart';

import '../audio/audio_bible.dart';
import '../data/bible_repository.dart';
import '../data/content_repository.dart';
import '../l10n/app_localizations.dart';
import '../state/app_settings.dart';
import '../themes/ocean_glass_theme.dart';
import '../widgets/glass_card.dart';
import '../widgets/grace_tree_animation.dart';
import '../widgets/ocean_glass_scaffold.dart';
import '../widgets/tree_art.dart';
import 'about_screen.dart';
import 'audio_screen.dart';
import 'bookmarks_screen.dart';
import 'books_screen.dart';
import 'search_screen.dart';
import 'daily_verse_screen.dart';
import 'reader_screen.dart';
import 'settings_screen.dart';
import 'themes_screen.dart';
import 'topics_screen.dart';

/// First page of the app: the grace tree, daily verse, continue reading and
/// the main menu — all in the selected language, on the selected wallpaper.
class HomeScreen extends StatefulWidget {
  final AppSettings settings;

  const HomeScreen({super.key, required this.settings});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Future<String?>? _dailyText;
  Future<Map<AppLanguage, String>>? _dailyAll;
  Future<String?>? _continueText;
  AppLanguage? _loadedFor;
  bool? _loadedTrilingual;

  AppSettings get settings => widget.settings;

  void _loadTexts(AppLanguage lang) {
    if (_loadedFor == lang &&
        _loadedTrilingual == settings.trilingual &&
        _dailyText != null) {
      return;
    }
    _loadedFor = lang;
    _loadedTrilingual = settings.trilingual;
    final repo = BibleRepository.instance;
    final daily = ContentRepository.instance.dailyFor(DateTime.now());
    _dailyText = repo.verse(lang, daily.book, daily.chapter, daily.verse);
    _dailyAll = () async {
      final m = <AppLanguage, String>{};
      for (final l in AppLanguage.values) {
        m[l] = await repo.verse(l, daily.book, daily.chapter, daily.verse) ?? '';
      }
      return m;
    }();
    _continueText = repo
        .chapter(lang, settings.lastBook, settings.lastChapter)
        .then((verses) => verses.isNotEmpty ? verses.first : null);
    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    settings.addListener(_onSettingsChanged);
    _loadTexts(settings.language);
  }

  @override
  void dispose() {
    settings.removeListener(_onSettingsChanged);
    super.dispose();
  }

  void _onSettingsChanged() {
    if (mounted) {
      _loadTexts(settings.language);
      setState(() {});
    }
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.settings.language != settings.language ||
        oldWidget.settings.trilingual != settings.trilingual) {
      _loadTexts(settings.language);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = LocalizationScope.of(context);
    final lang = settings.language;
    _loadTexts(lang); // memoized; safe to call during build
    final daily = ContentRepository.instance.dailyFor(DateTime.now());
    final repo = BibleRepository.instance;
    final lastBook = repo.book(settings.lastBook);

    return OceanGlassScaffold(
      animationsEnabled: settings.animations,
      isDark: settings.darkMode,
      body: SafeArea(
        child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Language control on its own full-width row (top) —
                      // the title below gets the whole portrait width.
                      Align(
                        alignment: Alignment.centerRight,
                        child: PopupMenuButton<String>(
                          tooltip: loc.t('selectLanguage'),
                          onSelected: (v) {
                            if (v == 'all') {
                              settings.setTrilingual(true);
                            } else {
                              settings.setTrilingual(false);
                              final l = AppLanguage.values.byName(v);
                              settings.setLanguage(l);
                              AudioBibleService.instance.setLanguage(l);
                            }
                          },
                          itemBuilder: (context) => [
                            ...AppLanguage.values.map((l) => PopupMenuItem(
                                  value: l.code,
                                  child: Text(
                                      l.nativeName == l.englishName
                                          ? l.nativeName
                                          : '${l.nativeName} (${l.englishName})'),
                                )),
                            PopupMenuItem(
                              value: 'all',
                              child: Text(loc.t('allLanguages')),
                            ),
                          ],
                          child: Chip(
                            avatar: const Icon(Icons.language, size: 18),
                            label: Text(
                              settings.trilingual
                                  ? 'All 3 languages (English + Hindi + Punjabi)'
                                  : lang.nativeName,
                              maxLines: 1,
                              softWrap: false,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const TreeLogo(size: 52),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    settings.trilingual
                                        ? AppLanguage.values
                                            .map((l) =>
                                                AppStrings.get(l, 'appName'))
                                            .join(' · ')
                                        : loc.t('appName'),
                                    maxLines: 1,
                                    softWrap: false,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(
                                            fontSize: 22,
                                            fontWeight: FontWeight.bold),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    loc.t('tagline'),
                                    maxLines: 1,
                                    softWrap: false,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(fontSize: 12),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              // Use the supplied logo animation instead of the retired static artwork.
              SliverToBoxAdapter(
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: GraceTreeAnimation(
                    width: double.infinity,
                    height: 210,
                    borderRadius: BorderRadius.circular(16),
                    animationsEnabled: settings.animations,
                  ),
                ),
              ),
              // daily verse card
              SliverToBoxAdapter(
                child: _card(
                  context,
                  child: InkWell(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => DailyVerseScreen(settings: settings)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            Icon(Icons.wb_sunny,
                                color: Theme.of(context).colorScheme.primary),
                            const SizedBox(width: 8),
                            Expanded(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(loc.t3('dailyVerseOf'),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                            fontWeight: FontWeight.bold)),
                              ),
                            ),
                          ]),
                          const SizedBox(height: 8),
                          FutureBuilder<String?>(
                            future: _dailyText,
                            builder: (context, snap) => Text(
                              snap.data ?? '…',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyLarge
                                  ?.copyWith(height: 1.4),
                            ),
                          ),
                          if (settings.trilingual)
                            FutureBuilder<Map<AppLanguage, String>>(
                              future: _dailyAll,
                              builder: (context, snap) {
                                if (!snap.hasData) {
                                  return const SizedBox.shrink();
                                }
                                final m = snap.data!;
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: AppLanguage.values
                                      .where((l) => l != lang)
                                      .map((l) => Padding(
                                            padding:
                                                const EdgeInsets.only(top: 6),
                                            child: Text(
                                              m[l] ?? '',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodySmall
                                                  ?.copyWith(
                                                    height: 1.35,
                                                    color: Theme.of(context)
                                                        .colorScheme
                                                        .onSurface
                                                        .withValues(
                                                            alpha: 0.75),
                                                  ),
                                            ),
                                          ))
                                      .toList(),
                                );
                              },
                            ),
                          const SizedBox(height: 8),
                          Text(
                            repo.displayRef(lang, daily),
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                    color:
                                        Theme.of(context).colorScheme.primary,
                                    fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              // continue reading
              SliverToBoxAdapter(
                child: _card(
                  context,
                  child: ListTile(
                    leading: const Icon(Icons.history),
                    title: Text(loc.t3('continueReading')),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${lastBook.nameIn(lang)} ${settings.lastChapter}'),
                        FutureBuilder<String?>(
                          future: _continueText,
                          builder: (context, snap) => Text(
                            snap.data ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ReaderScreen(
                          settings: settings,
                          bookId: settings.lastBook,
                          chapter: settings.lastChapter,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (settings.recent.length > 1)
                SliverToBoxAdapter(
                  child: _card(
                    context,
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(loc.t3('recentlyRead'),
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall
                                  ?.copyWith(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: settings.recent
                                .skip(1)
                                .take(8)
                                .map((key) {
                              final p = key.split('.');
                              final b = repo.book(p[0]);
                              return ActionChip(
                                label: Text('${b.nameIn(lang)} ${p[1]}'),
                                onPressed: () {
                                  settings.setLastRead(p[0], int.parse(p[1]));
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => ReaderScreen(
                                          settings: settings,
                                          bookId: p[0],
                                          chapter: int.parse(p[1])),
                                    ),
                                  );
                                },
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              // menu grid
              SliverPadding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 0.82,
                  ),
                  delegate: SliverChildListDelegate([
                    _menuItem(context, Icons.menu_book, loc.t3('readBible'),
                        () => BooksScreen(settings: settings)),
                    _menuItem(context, Icons.wb_sunny, loc.t3('dailyVerse'),
                        () => DailyVerseScreen(settings: settings)),
                    _menuItem(context, Icons.topic, loc.t3('topics'),
                        () => TopicsScreen(settings: settings)),
                    _menuItem(context, Icons.headphones, loc.t3('audioBible'),
                        () => AudioScreen(settings: settings)),
                    _menuItem(context, Icons.palette,
                        loc.t3('themesAndWallpapers'),
                        () => ThemesScreen(settings: settings)),
                    _menuItem(context, Icons.search, loc.t3('search'),
                        () => SearchScreen(settings: settings)),
                    _menuItem(context, Icons.bookmark, loc.t3('bookmarks'),
                        () => BookmarksScreen(settings: settings)),
                    _menuItem(context, Icons.settings, loc.t3('settings'),
                        () => SettingsScreen(settings: settings)),
                  ]),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.wifi_off, size: 16),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(loc.t('offlineNote'),
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodySmall),
                      ),
                      const SizedBox(width: 12),
                      InkWell(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => AboutScreen(settings: settings)),
                        ),
                        child: Text(loc.t('about'),
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                    color:
                                        Theme.of(context).colorScheme.primary)),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
    );
  }

  Widget _card(BuildContext context, {required Widget child}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      child: GlassCard(
        animationsEnabled: settings.animations,
        isDark: settings.darkMode,
        borderRadius: 14,
        padding: EdgeInsets.zero,
        child: child,
      ),
    );
  }

  Widget _menuItem(BuildContext context, IconData icon, String label,
      Widget Function() page) {
    final isDark = settings.darkMode;
    return GlassCard(
      animationsEnabled: settings.animations,
      isDark: isDark,
      borderRadius: 16,
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: () => Navigator.push(
            context, MaterialPageRoute(builder: (_) => page())),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon,
                  size: 32,
                  color: isDark
                      ? OceanGlassTheme.darkPrimaryAccent
                      : OceanGlassTheme.lightPrimaryAccent),
              const SizedBox(height: 8),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(label,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? OceanGlassTheme.darkPrimaryText
                            : OceanGlassTheme.lightPrimaryText)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
