import 'package:flutter/material.dart';

import '../audio/audio_bible.dart';
import '../data/bible_repository.dart';
import '../l10n/app_localizations.dart';
import '../state/app_settings.dart';
import '../themes/ocean_glass_theme.dart';
import '../widgets/glass_card.dart';
import '../widgets/ocean_glass_scaffold.dart';

/// Audio Bible: pick a book and chapter, then play it aloud in the current
/// language (offline text-to-speech).
class AudioScreen extends StatefulWidget {
  final AppSettings settings;

  const AudioScreen({super.key, required this.settings});

  @override
  State<AudioScreen> createState() => _AudioScreenState();
}

class _AudioScreenState extends State<AudioScreen>
    with SingleTickerProviderStateMixin {
  String _bookId = 'JHN';
  int _chapter = 3;
  AppLanguage? _audioLang;
  AnimationController? _rippleController;

  @override
  void initState() {
    super.initState();
    _audioLang = widget.settings.language;
    AudioBibleService.instance.setLanguage(_audioLang!);
    AudioBibleService.instance.addListener(_onAudioChanged);

    if (widget.settings.animations) {
      _rippleController = AnimationController(
        vsync: this,
        duration: const Duration(seconds: 2),
      )..repeat();
    }
  }

  @override
  void didUpdateWidget(covariant AudioScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.settings.animations != oldWidget.settings.animations) {
      if (widget.settings.animations) {
        _rippleController ??= AnimationController(
          vsync: this,
          duration: const Duration(seconds: 2),
        );
        _rippleController!.repeat();
      } else {
        _rippleController?.stop();
      }
    }
  }

  @override
  void dispose() {
    _rippleController?.dispose();
    AudioBibleService.instance.removeListener(_onAudioChanged);
    super.dispose();
  }

  void _onAudioChanged() => setState(() {});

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
    final warmAccent = isDark
        ? OceanGlassTheme.darkWarmAccent
        : OceanGlassTheme.lightWarmAccent;

    if (_audioLang != lang) {
      _audioLang = lang;
      AudioBibleService.instance.setLanguage(lang);
    }
    final repo = BibleRepository.instance;
    final books = repo.books;
    final book = repo.book(_bookId);
    final audio = AudioBibleService.instance;

    return OceanGlassScaffold(
      animationsEnabled: anim,
      isDark: isDark,
      appBar: AppBar(
        title: Text(
          loc.t3('audioBible'),
          style: TextStyle(color: primaryText, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: primaryAccent),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(top: 100, left: 20, right: 20, bottom: 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSelectionLabel(loc.t('selectBook'), primaryAccent),
            const SizedBox(height: 10),
            _buildGlassDropdown<String>(
              value: _bookId,
              items: books
                  .map((b) => DropdownMenuItem(
                        value: b.id,
                        child: Text(b.nameIn(lang),
                            style: TextStyle(color: primaryText)),
                      ))
                  .toList(),
              onChanged: (v) {
                if (v != null) {
                  setState(() {
                    _bookId = v;
                    _chapter = 1;
                  });
                }
              },
              isDark: isDark,
              anim: anim,
              primaryAccent: primaryAccent,
            ),
            const SizedBox(height: 20),
            _buildSelectionLabel(loc.t('selectChapter'), primaryAccent),
            const SizedBox(height: 10),
            _buildGlassDropdown<int>(
              value: _chapter,
              items: List.generate(
                  book.chapterCount,
                  (i) => DropdownMenuItem(
                      value: i + 1,
                      child: Text('${loc.t('chapter')} ${i + 1}',
                          style: TextStyle(color: primaryText)))),
              onChanged: (v) {
                if (v != null) setState(() => _chapter = v);
              },
              isDark: isDark,
              anim: anim,
              primaryAccent: primaryAccent,
            ),
            const SizedBox(height: 40),
            Center(
              child: Column(
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      if (anim && _rippleController != null)
                        AnimatedBuilder(
                          animation: _rippleController!,
                          builder: (context, child) {
                            return Container(
                              width: 90 + (_rippleController!.value * 30),
                              height: 90 + (_rippleController!.value * 30),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: primaryAccent.withValues(
                                    alpha: 0.25 *
                                        (1.0 - _rippleController!.value)),
                              ),
                            );
                          },
                        ),
                      InkWell(
                        onTap: () => _togglePlay(lang),
                        borderRadius: BorderRadius.circular(50),
                        child: Container(
                          width: 86,
                          height: 86,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: warmAccent,
                            boxShadow: [
                              BoxShadow(
                                color: warmAccent.withValues(alpha: 0.35),
                                blurRadius: 20,
                                spreadRadius: 4,
                              ),
                            ],
                          ),
                          child: Icon(
                            audio.speaking
                                ? Icons.stop_rounded
                                : Icons.play_arrow_rounded,
                            size: 48,
                            color: isDark
                                ? OceanGlassTheme.darkBgStart
                                : Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    audio.speaking
                        ? '${loc.t('playing')} ${audio.currentVerseIndex != null ? '${loc.t('verse')} ${audio.currentVerseIndex! + 1}' : ''}'
                        : loc.t('playChapter'),
                    style: TextStyle(
                      color: primaryText,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
            _buildSelectionLabel(loc.t('speechRate'), primaryAccent),
            const SizedBox(height: 8),
            // Speed indicator labels: 0.75x, 1x, 1.25x, 1.5x, 2x
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('0.75x',
                      style: TextStyle(color: secondaryText, fontSize: 11)),
                  Text('1.0x',
                      style: TextStyle(color: secondaryText, fontSize: 11)),
                  Text('1.25x',
                      style: TextStyle(color: secondaryText, fontSize: 11)),
                  Text('1.5x',
                      style: TextStyle(color: secondaryText, fontSize: 11)),
                  Text('2.0x',
                      style: TextStyle(color: secondaryText, fontSize: 11)),
                ],
              ),
            ),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: primaryAccent,
                inactiveTrackColor: isDark ? Colors.white10 : Colors.black12,
                thumbColor: primaryAccent,
                overlayColor: primaryAccent.withValues(alpha: 0.2),
                valueIndicatorColor: primaryAccent,
                valueIndicatorTextStyle: TextStyle(
                    color: isDark ? OceanGlassTheme.darkBgStart : Colors.white),
              ),
              child: Slider(
                min: 0.2,
                max: 0.9,
                divisions: 14,
                value: audio.rate,
                label: '${(audio.rate * 2.2).toStringAsFixed(2)}x',
                onChanged: (v) => audio.setRate(v),
              ),
            ),
            const SizedBox(height: 30),
            GlassCard(
              animationsEnabled: anim,
              isDark: isDark,
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: primaryAccent, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      loc.t('offlineNote'),
                      style: TextStyle(
                          color: secondaryText, fontSize: 13, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectionLabel(String label, Color accent) {
    return Text(
      label,
      style: TextStyle(
        color: accent,
        fontWeight: FontWeight.bold,
        fontSize: 15,
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _buildGlassDropdown<T>({
    required T value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
    required bool isDark,
    required bool anim,
    required Color primaryAccent,
  }) {
    return GlassCard(
      animationsEnabled: anim,
      isDark: isDark,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          icon: Icon(Icons.keyboard_arrow_down_rounded, color: primaryAccent),
          dropdownColor: isDark ? const Color(0xFF061A2B) : Colors.white,
          items: items,
          onChanged: onChanged,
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
