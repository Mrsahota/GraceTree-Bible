import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../l10n/app_localizations.dart';

/// Offline audio Bible: reads any verse/chapter aloud in the app language
/// using the device's text-to-speech engine (flutter_tts).
class AudioBibleService extends ChangeNotifier {
  AudioBibleService._();

  static final AudioBibleService instance = AudioBibleService._();

  final FlutterTts _tts = FlutterTts();

  bool _ready = false;
  bool _speaking = false;
  bool _stopped = true;
  double _rate = 0.45;
  int? _currentVerseIndex;

  /// Locale actually set on the TTS engine (may be a fallback).
  String? activeLocale;

  /// False when the device has no native voice for the requested language.
  bool languageAvailable = true;

  /// Candidate locales per language, most specific first. Punjabi India is
  /// Gurmukhi (pa-IN / pa-Guru-IN); Android and Chrome accept different codes.
  static const Map<AppLanguage, List<String>> _localeCandidates = {
    AppLanguage.en: ['en-IN', 'en-US', 'en-GB', 'en'],
    AppLanguage.hi: ['hi-IN', 'hi'],
    AppLanguage.pa: ['pa-IN', 'pa-Guru-IN', 'pa'],
  };

  bool get ready => _ready;
  bool get speaking => _speaking;
  int? get currentVerseIndex => _currentVerseIndex;
  double get rate => _rate;

  Future<void> init() async {
    if (_ready) return;
    try {
      await _tts.awaitSpeakCompletion(true);
      await _tts.setVolume(1.0);
      await _tts.setPitch(1.0);
    } catch (_) {
      // Some platforms (e.g. Chrome with no matching voice) throw here;
      // audio is best-effort and must never crash the app.
    }
    _ready = true;
  }

  /// Select the TTS voice for [lang]; returns false if the device has no
  /// voice for that language (falls back to English).
  Future<bool> setLanguage(AppLanguage lang) async {
    await init();
    final candidates = _localeCandidates[lang] ?? [lang.ttsLocale];
    String? chosen;
    var available = false;
    for (final c in candidates) {
      try {
        if (await _tts.isLanguageAvailable(c) == true) {
          chosen = c;
          available = true;
          break;
        }
      } catch (_) {
        // try the next candidate
      }
    }
    chosen ??= candidates.first;
    try {
      await _tts.setLanguage(chosen);
      await _tts.setSpeechRate(_rate);
    } catch (_) {
      // keep going with the engine's default voice
    }
    // If the platform exposes concrete voices, pick one matching the locale
    // (e.g. a 'pa-IN' voice) so pronunciation is native whenever possible.
    try {
      final voices = await _tts.getVoices();
      final list = (voices as List).whereType<Map>().toList();
      final prefix = chosen.split('-').first.toLowerCase();
      final want = chosen.toLowerCase().replaceAll('_', '-');
      Map? match;
      for (final v in list) {
        final vl =
            ((v['lang'] ?? v['locale'] ?? '') as String).toLowerCase().replaceAll('_', '-');
        if (vl.startsWith(prefix)) {
          match = v;
          if (vl.startsWith(want)) break;
        }
      }
      if (match != null) await _tts.setVoice(match);
    } catch (_) {
      // voice picking is best-effort
    }
    activeLocale = chosen;
    languageAvailable = available;
    return available;
  }

  Future<void> setRate(double r) async {
    _rate = r;
    await init();
    try {
      await _tts.setSpeechRate(r);
    } catch (_) {}
    notifyListeners();
  }

  Future<void> speak(String text) async {
    await init();
    _stopped = false;
    _speaking = true;
    notifyListeners();
    try {
      await _tts.speak(text);
    } catch (_) {}
    _speaking = false;
    notifyListeners();
  }

  Future<void> stop() async {
    _stopped = true;
    try {
      await _tts.stop();
    } catch (_) {}
    _speaking = false;
    _currentVerseIndex = null;
    notifyListeners();
  }

  /// Speak verses one by one. [onVerse] is called with the 0-based index of
  /// the verse that is currently being read, and -1 when finished/stopped.
  Future<void> speakVerses(
    List<String> verses, {
    void Function(int index)? onVerse,
  }) async {
    await init();
    _stopped = false;
    _speaking = true;
    notifyListeners();
    for (var i = 0; i < verses.length; i++) {
      if (_stopped) break;
      _currentVerseIndex = i;
      onVerse?.call(i);
      notifyListeners();
      final v = verses[i].trim();
      if (v.isNotEmpty) {
        try {
          await _tts.speak('${i + 1}. $v');
        } catch (_) {
          // keep reading the remaining verses even if one fails
        }
      }
    }
    _currentVerseIndex = null;
    _speaking = false;
    onVerse?.call(-1);
    notifyListeners();
  }
}
