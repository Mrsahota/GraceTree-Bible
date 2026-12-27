import 'package:flutter/material.dart';

import '../audio/audio_bible.dart';
import '../data/bible_repository.dart';
import '../l10n/app_localizations.dart';
import '../state/app_settings.dart';
import '../themes/ocean_glass_theme.dart';
import '../widgets/glass_card.dart';
import '../widgets/ocean_glass_scaffold.dart';
import 'about_screen.dart';

/// Settings: language, Bible versions, text size, clear marks, reset, about.
class SettingsScreen extends StatelessWidget {
  final AppSettings settings;

  const SettingsScreen({super.key, required this.settings});

  @override
  Widget build(BuildContext context) {
    final loc = LocalizationScope.of(context);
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
        title: Text(
          loc.t3('settings'),
          style: TextStyle(color: primaryText, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: primaryAccent),
      ),
      body: ListView(
        padding: const EdgeInsets.only(top: 100, left: 14, right: 14, bottom: 40),
        children: [
          _section(context, loc.t('selectLanguage'), primaryAccent),
          GlassCard(
            animationsEnabled: anim,
            isDark: isDark,
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ...AppLanguage.values.map((l) {
                  final isSelected =
                      !settings.trilingual && settings.language == l;
                  return RadioListTile<String>(
                    value: l.code,
                    groupValue:
                        settings.trilingual ? 'all' : settings.language.code,
                    activeColor: primaryAccent,
                    title: Text(
                      '${l.nativeName} (${l.englishName})',
                      style: TextStyle(
                        color: isSelected ? primaryText : secondaryText,
                        fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                    onChanged: (v) {
                      if (v == null) return;
                      settings.setTrilingual(false);
                      final lang = AppLanguage.values.byName(v);
                      settings.setLanguage(lang);
                      AudioBibleService.instance.setLanguage(lang);
                    },
                  );
                }),
                RadioListTile<String>(
                  value: 'all',
                  groupValue:
                      settings.trilingual ? 'all' : settings.language.code,
                  activeColor: primaryAccent,
                  title: Text(
                    loc.t('allLanguages'),
                    style: TextStyle(
                      color: settings.trilingual ? primaryText : secondaryText,
                      fontWeight: settings.trilingual
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                  onChanged: (v) {
                    if (v == null) return;
                    settings.setTrilingual(true);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _section(context, loc.t('appearance'), primaryAccent),
          GlassCard(
            animationsEnabled: anim,
            isDark: isDark,
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                SwitchListTile(
                  activeColor: primaryAccent,
                  title: Text(loc.t3('showAllLanguages'),
                      style: TextStyle(color: primaryText)),
                  value: settings.trilingual,
                  onChanged: (v) => settings.setTrilingual(v),
                ),
                Divider(
                    height: 1,
                    color: isDark ? Colors.white10 : Colors.black12),
                SwitchListTile(
                  activeColor: primaryAccent,
                  title: Text(loc.t3('darkMode'),
                      style: TextStyle(color: primaryText)),
                  value: settings.darkMode,
                  onChanged: (v) => settings.setDarkMode(v),
                ),
                Divider(
                    height: 1,
                    color: isDark ? Colors.white10 : Colors.black12),
                SwitchListTile(
                  activeColor: primaryAccent,
                  title: Text(loc.t3('animations'),
                      style: TextStyle(color: primaryText)),
                  value: settings.animations,
                  onChanged: (v) => settings.setAnimations(v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _section(context, 'ਬਾਈਬਲ ਦਾ ਸੰਸਕਰਣ | ' + loc.t('bibleVersion'), primaryAccent),
          FutureBuilder(
            future: Future.wait([
              BibleRepository.instance.text(AppLanguage.en),
              BibleRepository.instance.text(AppLanguage.hi),
              BibleRepository.instance.text(AppLanguage.pa),
            ]),
            builder: (context, snap) {
              if (!snap.hasData) {
                return LinearProgressIndicator(color: primaryAccent);
              }
              final texts = snap.data as List<dynamic>;
              return GlassCard(
                animationsEnabled: anim,
                isDark: isDark,
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    _versionTile(context, AppLanguage.en, texts[0], primaryText,
                        secondaryText, primaryAccent),
                    Divider(
                        height: 1,
                        color: isDark ? Colors.white10 : Colors.black12),
                    _versionTile(context, AppLanguage.hi, texts[1], primaryText,
                        secondaryText, primaryAccent),
                    Divider(
                        height: 1,
                        color: isDark ? Colors.white10 : Colors.black12),
                    _versionTile(context, AppLanguage.pa, texts[2], primaryText,
                        secondaryText, primaryAccent),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 24),
          _section(context, loc.t('fontSize'), primaryAccent),
          GlassCard(
            animationsEnabled: anim,
            isDark: isDark,
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 14),
            child: Column(
              children: [
                Text(
                  'Aa',
                  style: TextStyle(
                    fontSize: settings.fontSize,
                    color: primaryText,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 10),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: primaryAccent,
                    inactiveTrackColor:
                        isDark ? Colors.white10 : Colors.black12,
                    thumbColor: primaryAccent,
                  ),
                  child: Slider(
                    min: 14,
                    max: 30,
                    divisions: 16,
                    value: settings.fontSize,
                    label: settings.fontSize.toStringAsFixed(0),
                    onChanged: (v) => settings.setFontSize(v),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _section(context, loc.t('highlights'), primaryAccent),
          GlassCard(
            animationsEnabled: anim,
            isDark: isDark,
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.cleaning_services, color: secondaryText),
                  title: Text(loc.t('clearMarks'),
                      style: TextStyle(color: primaryText)),
                  onTap: () => settings.clearMarks(),
                ),
                Divider(
                    height: 1,
                    color: isDark ? Colors.white10 : Colors.black12),
                ListTile(
                  leading:
                      const Icon(Icons.delete_forever, color: Colors.redAccent),
                  title: Text(loc.t('resetAll'),
                      style: const TextStyle(color: Colors.redAccent)),
                  onTap: () async {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (dctx) => AlertDialog(
                        backgroundColor: isDark
                            ? const Color(0xFF061A2B)
                            : Colors.white,
                        title: Text(loc.t('resetAll'),
                            style: TextStyle(color: primaryText)),
                        content: Text(loc.t('resetAll'),
                            style: TextStyle(color: secondaryText)),
                        actions: [
                          TextButton(
                              onPressed: () => Navigator.pop(dctx, false),
                              child: Text(loc.t('cancel'),
                                  style: TextStyle(color: secondaryText))),
                          TextButton(
                              onPressed: () => Navigator.pop(dctx, true),
                              child: Text(loc.t('ok'),
                                  style: const TextStyle(
                                      color: Colors.redAccent))),
                        ],
                      ),
                    );
                    if (ok == true) await settings.resetAll();
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          GlassCard(
            animationsEnabled: anim,
            isDark: isDark,
            padding: EdgeInsets.zero,
            child: ListTile(
              leading: Icon(Icons.info_outline, color: secondaryText),
              title: Text(loc.t('about'), style: TextStyle(color: primaryText)),
              trailing: Icon(Icons.chevron_right, color: primaryAccent),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => AboutScreen(settings: settings)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _section(BuildContext context, String title, Color accent) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          color: accent,
          fontWeight: FontWeight.bold,
          fontSize: 13,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _versionTile(BuildContext context, AppLanguage lang, dynamic text,
      Color primaryText, Color secondaryText, Color accent) {
    return ListTile(
      leading: Icon(Icons.menu_book, color: accent),
      title: Text(
        text.versionNameIn(lang),
        style: TextStyle(color: primaryText, fontWeight: FontWeight.bold),
      ),
      subtitle: Text(
        '${lang.nativeName} — ${text.license}',
        style: TextStyle(color: secondaryText),
      ),
      dense: true,
    );
  }
}
