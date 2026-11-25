import 'package:flutter/material.dart';

import '../audio/audio_bible.dart';
import '../data/bible_repository.dart';
import '../l10n/app_localizations.dart';
import '../state/app_settings.dart';

/// Audio Bible: pick a book and chapter, then play it aloud in the current
/// language (offline text-to-speech).
class AudioScreen extends StatefulWidget {
  final AppSettings settings;

  const AudioScreen({super.key, required this.settings});

  @override
  State<AudioScreen> createState() => _AudioScreenState();
}

class _AudioScreenState extends State<AudioScreen> {
  String _bookId = 'JHN';
  int _chapter = 3;
  AppLanguage? _audioLang;

  @override
  void initState() {
    super.initState();
    _audioLang = widget.settings.language;
    AudioBibleService.instance.setLanguage(_audioLang!);
    AudioBibleService.instance.addListener(_onAudioChanged);
  }

  @override
  void dispose() {
    AudioBibleService.instance.removeListener(_onAudioChanged);
    super.dispose();
  }

  void _onAudioChanged() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final loc = LocalizationScope.of(context);
    final lang = widget.settings.language;
    if (_audioLang != lang) {
      _audioLang = lang;
      AudioBibleService.instance.setLanguage(lang);
    }
    final repo = BibleRepository.instance;
    final books = repo.books;
    final book = repo.book(_bookId);
    final audio = AudioBibleService.instance;

    return Scaffold(
      appBar: AppBar(title: Text(loc.t3('audioBible'))),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(loc.t('selectBook'),
                style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                border: Border.all(color: Theme.of(context).dividerColor),
                borderRadius: BorderRadius.circular(10),
              ),
              child: DropdownButton<String>(
                value: _bookId,
                isExpanded: true,
                underline: const SizedBox.shrink(),
                items: books
                    .map((b) => DropdownMenuItem(
                          value: b.id,
                          child: Text(b.nameIn(lang)),
                        ))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() {
                    _bookId = v;
                    _chapter = 1;
                  });
                },
              ),
            ),
            const SizedBox(height: 14),
            Text(loc.t('selectChapter'),
                style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                border: Border.all(color: Theme.of(context).dividerColor),
                borderRadius: BorderRadius.circular(10),
              ),
              child: DropdownButton<int>(
                value: _chapter,
                isExpanded: true,
                underline: const SizedBox.shrink(),
                items: List.generate(
                    book.chapterCount,
                    (i) => DropdownMenuItem(
                        value: i + 1,
                        child: Text('${loc.t('chapter')} ${i + 1}'))),
                onChanged: (v) {
                  if (v != null) setState(() => _chapter = v);
                },
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton.filled(
                  iconSize: 40,
                  icon: Icon(audio.speaking ? Icons.stop : Icons.play_arrow),
                  onPressed: () => _togglePlay(lang),
                ),
                const SizedBox(width: 16),
                if (audio.speaking)
                  IconButton(
                    iconSize: 32,
                    icon: const Icon(Icons.stop_circle_outlined),
                    onPressed: () => audio.stop(),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                audio.speaking
                    ? '${loc.t('playing')} ${audio.currentVerseIndex != null ? '${loc.t('verse')} ${audio.currentVerseIndex! + 1}' : ''}'
                    : loc.t('playChapter'),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
            const SizedBox(height: 24),
            Text(loc.t('speechRate'),
                style: const TextStyle(fontWeight: FontWeight.bold)),
            Slider(
              min: 0.2,
              max: 0.9,
              divisions: 14,
              value: audio.rate,
              label: audio.rate.toStringAsFixed(2),
              onChanged: (v) => audio.setRate(v),
            ),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(loc.t('offlineNote'),
                          style: Theme.of(context).textTheme.bodySmall),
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

  Future<void> _togglePlay(AppLanguage lang) async {
    final audio = AudioBibleService.instance;
    final loc = LocalizationScope.of(context);
    if (audio.speaking) {
      await audio.stop();
      return;
    }
    final ok = await audio.setLanguage(lang);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(loc.t('voiceNotAvailable'))));
    }
    final verses =
        await BibleRepository.instance.chapter(lang, _bookId, _chapter);
    await audio.speakVerses(verses);
  }
}
