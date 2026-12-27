import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../audio/audio_bible.dart';
import '../data/bible_repository.dart';
import '../data/content_repository.dart';
import '../l10n/app_localizations.dart';
import '../models/bible.dart';
import '../state/app_settings.dart';
import '../themes/ocean_glass_theme.dart';
import '../widgets/glass_card.dart';
import '../widgets/ocean_glass_scaffold.dart';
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
  bool? _loadedTrilingual;

  @override
  void initState() {
    super.initState();
    widget.settings.addListener(_onSettingsChanged);
  }

  @override
  void dispose() {
    widget.settings.removeListener(_onSettingsChanged);
    super.dispose();
  }

  void _onSettingsChanged() {
    if (mounted) {
      _load(widget.settings.language);
      setState(() {});
    }
  }

  void _load(AppLanguage lang) {
    if (_loadedFor == lang &&
        _loadedTrilingual == widget.settings.trilingual &&
        _allFuture != null) {
      return;
    }
    _loadedFor = lang;
    _loadedTrilingual = widget.settings.trilingual;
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

    _load(lang);
    final repo = BibleRepository.instance;
    final today = ContentRepository.instance.dailyFor(DateTime.now());

    return OceanGlassScaffold(
      animationsEnabled: anim,
      isDark: isDark,
      appBar: AppBar(
        title: Text(loc.t3('dailyVerse'),
            style: TextStyle(color: primaryText, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: primaryAccent),
      ),
      body: FutureBuilder<Map<String, String>>(
        future: _allFuture,
        builder: (context, snap) {
          if (!snap.hasData) {
            return Center(
                child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(color: primaryAccent),
                const SizedBox(height: 10),
                Text(loc.t('loadingBible'),
                    style: TextStyle(color: secondaryText)),
              ],
            ));
          }
          final texts = snap.data!;
          final todayText = texts[today.key] ?? '';
          return ListView(
            padding: const EdgeInsets.fromLTRB(12, 100, 12, 12),
            children: [
              GlassCard(
                animationsEnabled: anim,
                isDark: isDark,
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Icon(Icons.wb_sunny, color: primaryAccent),
                      const SizedBox(width: 8),
                      Text(loc.t('dailyVerseOf'),
                          style: TextStyle(
                              color: primaryText,
                              fontSize: 18,
                              fontWeight: FontWeight.bold)),
                    ]),
                    const SizedBox(height: 16),
                    Text(todayText,
                        style: TextStyle(
                            color: primaryText,
                            height: 1.6,
                            fontSize: 22,
                            fontWeight: FontWeight.w300)),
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
                                      padding: const EdgeInsets.only(top: 8),
                                      child: Text(
                                        m[l] ?? '',
                                        style: TextStyle(
                                          height: 1.5,
                                          fontSize: 16,
                                          color: secondaryText,
                                        ),
                                      ),
                                    ))
                                .toList(),
                          );
                        },
                      ),
                    const SizedBox(height: 12),
                    Text(repo.displayRef(lang, today),
                        style: TextStyle(
                            color: primaryAccent,
                            fontSize: 16,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    Wrap(spacing: 8, runSpacing: 8, children: [
                      _actionButton(
                        icon: Icons.menu_book,
                        label: loc.t('readInContext'),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ReaderScreen(
                                settings: widget.settings,
                                bookId: today.book,
                                chapter: today.chapter),
                          ),
                        ),
                        isPrimary: true,
                        primaryAccent: primaryAccent,
                        primaryText: primaryText,
                        secondaryText: secondaryText,
                        isDark: isDark,
                      ),
                      _actionButton(
                        icon: Icons.copy,
                        label: loc.t('copyVerse'),
                        onPressed: () {
                          Clipboard.setData(ClipboardData(
                              text:
                                  '${repo.displayRef(lang, today)} — $todayText'));
                          ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(loc.t('copied'))));
                        },
                        primaryAccent: primaryAccent,
                        primaryText: primaryText,
                        secondaryText: secondaryText,
                        isDark: isDark,
                      ),
                      _actionButton(
                        icon: Icons.play_arrow,
                        label: loc.t('playVerse'),
                        onPressed: () {
                          final audio = AudioBibleService.instance;
                          audio.setLanguage(lang).then((ok) {
                            if (!mounted) return;
                            if (!ok) {
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                        content: Text(
                                            loc.t('voiceNotAvailable'))));
                              }
                            }
                            audio.speak(
                                '${repo.displayRef(lang, today)}. $todayText');
                          });
                        },
                        primaryAccent: primaryAccent,
                        primaryText: primaryText,
                        secondaryText: secondaryText,
                        isDark: isDark,
                      ),
                    ]),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.only(left: 8, bottom: 8),
                child: Text(
                  loc.t('recentVerses') ?? 'Recent Verses',
                  style: TextStyle(
                      color: primaryText,
                      fontSize: 20,
                      fontWeight: FontWeight.bold),
                ),
              ),
              ...ContentRepository.instance.dailyVerses.map((key) {
                final r = VerseRef.fromKey(key);
                final isToday = key == today.key;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: GlassCard(
                    animationsEnabled: anim,
                    isDark: isDark,
                    padding: EdgeInsets.zero,
                    opacityOverride: isToday ? 0.7 : 0.4,
                    child: ListTile(
                      leading:
                          Icon(Icons.format_quote, color: primaryAccent),
                      title: Text(texts[key] ?? '…',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: primaryText)),
                      subtitle: Text(repo.displayRef(lang, r),
                          style: TextStyle(color: secondaryText)),
                      trailing:
                          Icon(Icons.chevron_right, color: secondaryText),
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
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }

  Widget _actionButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    required Color primaryAccent,
    required Color primaryText,
    required Color secondaryText,
    required bool isDark,
    bool isPrimary = false,
  }) {
    return TextButton.icon(
      onPressed: onPressed,
      icon: Icon(icon,
          size: 18,
          color: isPrimary
              ? (isDark ? OceanGlassTheme.darkBgStart : Colors.white)
              : primaryAccent),
      label: Text(label),
      style: TextButton.styleFrom(
        backgroundColor: isPrimary
            ? primaryAccent
            : (isDark ? Colors.white10 : Colors.black12),
        foregroundColor: isPrimary
            ? (isDark ? OceanGlassTheme.darkBgStart : Colors.white)
            : primaryText,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
