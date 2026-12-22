import 'package:flutter/material.dart';

import '../audio/audio_bible.dart';
import '../data/bible_repository.dart';
import '../l10n/app_localizations.dart';
import '../state/app_settings.dart';
import 'about_screen.dart';

/// Settings: language, Bible versions, text size, clear marks, reset, about.
class SettingsScreen extends StatelessWidget {
  final AppSettings settings;

  const SettingsScreen({super.key, required this.settings});

  @override
  Widget build(BuildContext context) {
    final loc = LocalizationScope.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(loc.t3('settings'))),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          _section(context, loc.t('selectLanguage')),
          Card(
            child: Column(
              children: [
                ...AppLanguage.values.map((l) {
                  return RadioListTile<String>(
                    value: l.code,
                    groupValue:
                        settings.trilingual ? 'all' : settings.language.code,
                    title: Text('${l.nativeName} (${l.englishName})'),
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
                  title: Text(loc.t('allLanguages')),
                  onChanged: (v) {
                    if (v == null) return;
                    settings.setTrilingual(true);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _section(context, loc.t('appearance')),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: Text(loc.t3('showAllLanguages')),
                  value: settings.trilingual,
                  onChanged: (v) => settings.setTrilingual(v),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: Text(loc.t3('darkMode')),
                  value: settings.darkMode,
                  onChanged: (v) => settings.setDarkMode(v),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: Text(loc.t3('animations')),
                  value: settings.animations,
                  onChanged: (v) => settings.setAnimations(v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _section(context, loc.t('bibleVersion')),
          FutureBuilder(
            future: Future.wait([
              BibleRepository.instance.text(AppLanguage.en),
              BibleRepository.instance.text(AppLanguage.hi),
              BibleRepository.instance.text(AppLanguage.pa),
            ]),
            builder: (context, snap) {
              if (!snap.hasData) return const LinearProgressIndicator();
              final texts = snap.data as List<dynamic>;
              return Card(
                child: Column(
                  children: [
                    _versionTile(context, AppLanguage.en, texts[0]),
                    const Divider(height: 1),
                    _versionTile(context, AppLanguage.hi, texts[1]),
                    const Divider(height: 1),
                    _versionTile(context, AppLanguage.pa, texts[2]),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 14),
          _section(context, loc.t('fontSize')),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  Text('Aa', style: TextStyle(fontSize: settings.fontSize)),
                  Slider(
                    min: 14,
                    max: 30,
                    divisions: 16,
                    value: settings.fontSize,
                    label: settings.fontSize.toStringAsFixed(0),
                    onChanged: (v) => settings.setFontSize(v),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          _section(context, loc.t('highlights')),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.cleaning_services),
                  title: Text(loc.t('clearMarks')),
                  onTap: () => settings.clearMarks(),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.delete_forever, color: Colors.red),
                  title: Text(loc.t('resetAll')),
                  onTap: () async {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (dctx) => AlertDialog(
                        title: Text(loc.t('resetAll')),
                        content: Text(loc.t('resetAll')),
                        actions: [
                          TextButton(
                              onPressed: () => Navigator.pop(dctx, false),
                              child: Text(loc.t('cancel'))),
                          TextButton(
                              onPressed: () => Navigator.pop(dctx, true),
                              child: Text(loc.t('ok'))),
                        ],
                      ),
                    );
                    if (ok == true) await settings.resetAll();
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: ListTile(
              leading: const Icon(Icons.info_outline),
              title: Text(loc.t('about')),
              trailing: const Icon(Icons.chevron_right),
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

  Widget _section(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 6),
      child: Text(title,
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontWeight: FontWeight.bold)),
    );
  }

  Widget _versionTile(BuildContext context, AppLanguage lang, dynamic text) {
    return ListTile(
      leading: const Icon(Icons.menu_book),
      title: Text(text.versionNameIn(lang)),
      subtitle: Text('${lang.nativeName} — ${text.license}'),
      dense: true,
    );
  }
}
