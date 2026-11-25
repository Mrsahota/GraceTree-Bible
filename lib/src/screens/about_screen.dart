import 'package:flutter/material.dart';

import '../data/bible_repository.dart';
import '../l10n/app_localizations.dart';
import '../state/app_settings.dart';

/// About: what the app is, credits and licenses of the bundled texts/fonts.
class AboutScreen extends StatelessWidget {
  final AppSettings settings;

  const AboutScreen({super.key, required this.settings});

  @override
  Widget build(BuildContext context) {
    final loc = LocalizationScope.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(loc.t3('about'))),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(loc.t('appName'),
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text(loc.t('tagline'),
                      style: Theme.of(context).textTheme.bodyMedium),
                  const SizedBox(height: 10),
                  Text(loc.t('offlineNote'),
                      style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(loc.t('credits'),
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  _credit(context, 'English — King James Version (KJV)',
                      'Public Domain. Source: thiagobodruk/bible (json/en_kjv.json).'),
                  _credit(context, 'Hindi — Hindi Bible (IRV, FreeBiblesIndia)',
                      'CC BY-SA 4.0 — FreeBiblesIndia/Hindi_Bible (freebiblesindia.in).'),
                  _credit(context, 'Punjabi — Punjabi Bible (IRV, FreeBiblesIndia)',
                      'CC BY-SA 4.0 — FreeBiblesIndia/Punjabi_Bible, rev. of the public domain Punjabi Bible 1945.'),
                  _credit(context, 'Fonts',
                      'EB Garamond, Playfair Display, Roboto, Roboto Mono, Caveat, Noto Serif/Sans Devanagari, Noto Serif/Sans Gurmukhi, Noto Sans — SIL Open Font License 1.1 (Google Fonts).'),
                  _credit(context, 'Audio',
                      'Offline text-to-speech via the device TTS engine (flutter_tts) in en-IN, hi-IN and pa-IN.'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          FutureBuilder<List<dynamic>>(
            future: Future.wait(AppLanguage.values
                .map((l) => BibleRepository.instance.text(l))
                .toList()),
            builder: (context, snap) {
              if (!snap.hasData) {
                return const Card(child: LinearProgressIndicator());
              }
              final texts = snap.data as List<dynamic>;
              return Card(
                child: Column(
                  children: [
                    for (var i = 0; i < AppLanguage.values.length; i++)
                      ListTile(
                        dense: true,
                        leading: const Icon(Icons.menu_book),
                        title: Text(texts[i].version),
                        subtitle: Text(
                            '${AppLanguage.values[i].nativeName} — ${texts[i].license}'),
                      ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          Center(
            child: Text('Grace Tree Bible — v1.0.0',
                style: Theme.of(context).textTheme.bodySmall),
          ),
        ],
      ),
    );
  }

  Widget _credit(BuildContext context, String title, String body) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 2),
          Text(body, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}
