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

  bool get ready => _ready;
  bool get speaking => _speaking;
  int? get currentVerseIndex => _currentVerseIndex;
  double get rate => _rate;

  Future<void> init() async {
    if (_ready) return;
    await _tts.awaitSpeakCompletion(true);
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.0);
    _ready = true;
  }

  /// Select the TTS voice for [lang]; returns false if the device has no
  /// voice for that language (falls back to English).
  Future<bool> setLanguage(AppLanguage lang) async {
    await init();
    final available = await _tts.isLanguageAvailable(lang.ttsLocale);
    await _tts.setLanguage(available ? lang.ttsLocale : 'en-IN');
    await _tts.setSpeechRate(_rate);
    return available;
  }

  Future<void> setRate(double r) async {
    _rate = r;
    await init();
    await _tts.setSpeechRate(r);
    notifyListeners();
  }

  Future<void> speak(String text) async {
    await init();
    _stopped = false;
    _speaking = true;
    notifyListeners();
    await _tts.speak(text);
    _speaking = false;
    notifyListeners();
  }

  Future<void> stop() async {
    _stopped = true;
    await _tts.stop();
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
        await _tts.speak('${i + 1}. $v');
      }
    }
    _currentVerseIndex = null;
    _speaking = false;
    onVerse?.call(-1);
    notifyListeners();
  }
}
