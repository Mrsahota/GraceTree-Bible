import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../audio/audio_bible.dart';
import '../data/bible_repository.dart';
import '../data/content_repository.dart';
import '../l10n/app_localizations.dart';
import '../models/bible.dart';
import '../state/app_settings.dart';
import '../themes/ocean_glass_theme.dart';
import '../themes/verse_fonts.dart';
import '../widgets/bible_location_picker.dart';
import '../widgets/glass_card.dart';
import '../widgets/ocean_glass_scaffold.dart';

/// Chapter photos for the key chapters; other chapters get a themed placeholder.
const Map<String, String> chapterPhotos = {
  'GEN.1': 'assets/images/chapters/GEN.1.jpg',
  'GEN.3': 'assets/images/chapters/GEN.3.jpg',
  'EXO.20': 'assets/images/chapters/EXO.20.jpg',
  'PSA.23': 'assets/images/chapters/PSA.23.jpg',
  'ISA.53': 'assets/images/chapters/ISA.53.jpg',
  'MAT.5': 'assets/images/chapters/MAT.5.jpg',
  'LUK.15': 'assets/images/chapters/LUK.15.jpg',
  'JHN.3': 'assets/images/chapters/JHN.3.jpg',
  'JHN.11': 'assets/images/chapters/JHN.11.jpg',
  'ACT.2': 'assets/images/chapters/ACT.2.jpg',
  'ROM.8': 'assets/images/chapters/ROM.8.jpg',
  '1CO.13': 'assets/images/chapters/1CO.13.jpg',
  'HEB.11': 'assets/images/chapters/HEB.11.jpg',
  'REV.21': 'assets/images/chapters/REV.21.jpg',
};

/// Reader: one chapter of the Bible with per-verse fonts/colors, highlights,
/// bookmarks, verse notes, chapter photo, chapter conclusion and audio.
class ReaderScreen extends StatefulWidget {
  final AppSettings settings;
  final String bookId;
  final int chapter;

  /// When set, scroll to this 1-based verse after the chapter loads.
  final int? initialVerse;

  const ReaderScreen({
    super.key,
    required this.settings,
    required this.bookId,
    required this.chapter,
    this.initialVerse,
  });

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  Future<Map<AppLanguage, List<String>>>? _allFuture;
  AppLanguage? _loadedFor;
  int _playingVerse = -1;
  final Map<int, GlobalKey> _verseKeys = {};
  final ScrollController _readerScrollController = ScrollController();
  final Map<int, Offset> _touchPoints = {};
  bool _initialVerseScrollStarted = false;
  double? _pinchStartDistance;
  double? _pinchStartFontSize;
  double? _pinchFontSize;

  AppSettings get settings => widget.settings;
  double get _readerFontSize => _pinchFontSize ?? settings.fontSize;

  void _load(AppLanguage lang) {
    if (_loadedFor == lang && _allFuture != null) return;
    _loadedFor = lang;
    final repo = BibleRepository.instance;
    _allFuture = () async {
      final m = <AppLanguage, List<String>>{};
      for (final l in AppLanguage.values) {
        m[l] = await repo.chapter(l, widget.bookId, widget.chapter);
      }
      return m;
    }();
    AudioBibleService.instance.setLanguage(lang);
  }

  @override
  void initState() {
    super.initState();
    AudioBibleService.instance.addListener(_onAudio);
  }

  @override
  void didUpdateWidget(covariant ReaderScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.bookId != widget.bookId ||
        oldWidget.chapter != widget.chapter) {
      _loadedFor = null;
      _playingVerse = -1;
      _initialVerseScrollStarted = false;
      _verseKeys.clear();
    }
  }

  @override
  void dispose() {
    AudioBibleService.instance.removeListener(_onAudio);
    AudioBibleService.instance.stop();
    _readerScrollController.dispose();
    super.dispose();
  }

  void _onAudio() {
    final idx = AudioBibleService.instance.currentVerseIndex;
    if (idx == _playingVerse) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _playingVerse = idx ?? -1);
    });
  }

  double _verseScrollWeight(
      int index, List<String> verses, Map<AppLanguage, List<String>> all) {
    var weight = 36.0 + verses[index].runes.length.toDouble();
    if (settings.trilingual) {
      for (final language in AppLanguage.values.where((l) => l != settings.language)) {
        final translated = all[language];
        if (translated != null && index < translated.length) {
          weight += translated[index].runes.length.toDouble() * 0.85;
        }
      }
    }
    return weight;
  }

  Future<void> _scrollToInitialVerse(
      List<String> verses, Map<AppLanguage, List<String>> all) async {
    final requested = widget.initialVerse;
    if (requested == null || verses.isEmpty) return;
    final target = (requested - 1).clamp(0, verses.length - 1).toInt();
    _verseKeys.putIfAbsent(target, () => GlobalKey());

    var totalWeight = 0.0;
    var precedingWeight = 0.0;
    for (var index = 0; index < verses.length; index++) {
      final weight = _verseScrollWeight(index, verses, all);
      totalWeight += weight;
      if (index < target) precedingWeight += weight;
    }
    final targetProgress = totalWeight == 0
        ? 0.0
        : (precedingWeight + _verseScrollWeight(target, verses, all) / 2) /
            totalWeight;

    await WidgetsBinding.instance.endOfFrame;
    if (!mounted || !_readerScrollController.hasClients) return;
    final initialPosition = _readerScrollController.position;
    final initialOffset = (initialPosition.maxScrollExtent * targetProgress)
        .clamp(0.0, initialPosition.maxScrollExtent)
        .toDouble();
    _readerScrollController.jumpTo(initialOffset);

    for (var attempt = 0; attempt < 6; attempt++) {
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted || !_readerScrollController.hasClients) return;
      final targetContext = _verseKeys[target]?.currentContext;
      if (targetContext != null) {
        await Scrollable.ensureVisible(
          targetContext,
          duration: const Duration(milliseconds: 250),
          alignment: 0.15,
        );
        if (!mounted) return;
        return;
      }

      final visible = <MapEntry<int, double>>[];
      for (final entry in _verseKeys.entries) {
        final verseContext = entry.value.currentContext;
        final renderObject = verseContext?.findRenderObject();
        if (renderObject is RenderBox && renderObject.hasSize) {
          visible.add(MapEntry(
            entry.key,
            renderObject.localToGlobal(Offset.zero).dy,
          ));
        }
      }
      if (visible.isEmpty) continue;
      visible.sort((a, b) => a.key.compareTo(b.key));

      var measuredHeight = 0.0;
      var measuredPairs = 0;
      for (var i = 1; i < visible.length; i++) {
        final indexGap = visible[i].key - visible[i - 1].key;
        if (indexGap > 0) {
          measuredHeight +=
              (visible[i].value - visible[i - 1].value).abs() / indexGap;
          measuredPairs++;
        }
      }
      final averageHeight = measuredPairs == 0
          ? _readerScrollController.position.viewportDimension / 4
          : measuredHeight / measuredPairs;
      final visibleCenter = (visible.first.key + visible.last.key) / 2;
      final position = _readerScrollController.position;
      final correctedOffset = (position.pixels +
              (target - visibleCenter) * averageHeight)
          .clamp(0.0, position.maxScrollExtent)
          .toDouble();
      if ((correctedOffset - position.pixels).abs() < 1) return;
      _readerScrollController.jumpTo(correctedOffset);
    }
  }

  void _adjustFontSize(double change) {
    final next = (settings.fontSize + change).clamp(14.0, 30.0).toDouble();
    if (next == settings.fontSize) return;
    settings.setFontSize(next);
    setState(() {});
  }

  void _onReaderPointerDown(PointerDownEvent event) {
    _touchPoints[event.pointer] = event.localPosition;
    if (_touchPoints.length == 2) {
      final points = _touchPoints.values.toList(growable: false);
      final distance = (points[0] - points[1]).distance;
      if (distance > 0) {
        _pinchStartDistance = distance;
        _pinchStartFontSize = _readerFontSize;
        _pinchFontSize = _readerFontSize;
      }
    }
  }

  void _onReaderPointerMove(PointerMoveEvent event) {
    if (!_touchPoints.containsKey(event.pointer)) return;
    _touchPoints[event.pointer] = event.localPosition;
    final startDistance = _pinchStartDistance;
    final startFontSize = _pinchStartFontSize;
    if (startDistance == null || startFontSize == null || _touchPoints.length < 2) {
      return;
    }
    final points = _touchPoints.values.toList(growable: false);
    final distance = (points[0] - points[1]).distance;
    final next = (startFontSize * distance / startDistance)
        .clamp(14.0, 30.0)
        .toDouble();
    if ((next - _readerFontSize).abs() >= 0.1) {
      setState(() => _pinchFontSize = next);
    }
  }

  void _onReaderPointerEnd(PointerEvent event) {
    final wasPinching = _pinchStartDistance != null;
    _touchPoints.remove(event.pointer);
    if (!wasPinching || _touchPoints.length >= 2) return;

    final finalSize = _pinchFontSize;
    _pinchStartDistance = null;
    _pinchStartFontSize = null;
    _pinchFontSize = null;
    if (finalSize != null) settings.setFontSize(finalSize);
    if (mounted) setState(() {});
  }

  Widget _fontZoomControls(BuildContext context, AppLocalizations loc, bool isDark, Color primaryAccent, Color primaryText) {
    return Container(
      color: isDark ? Colors.black26 : Colors.white24,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        child: Row(
          children: [
            Icon(Icons.text_fields, color: primaryAccent),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '${loc.t('fontSize')}: ${_readerFontSize.round()}',
                style: TextStyle(color: primaryText, fontWeight: FontWeight.bold),
              ),
            ),
            IconButton(
              tooltip: '${loc.t('fontSize')} −',
              onPressed: settings.fontSize > 14
                  ? () => _adjustFontSize(-2)
                  : null,
              icon: Icon(Icons.remove, color: primaryAccent),
            ),
            IconButton(
              tooltip: '${loc.t('fontSize')} +',
              onPressed: settings.fontSize < 30
                  ? () => _adjustFontSize(2)
                  : null,
              icon: Icon(Icons.add, color: primaryAccent),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = LocalizationScope.of(context);
    final lang = settings.language;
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

    _load(lang);
    final book = BibleRepository.instance.book(widget.bookId);
    final photoKey = '${widget.bookId}.${widget.chapter}';
    final photo = chapterPhotos[photoKey];
    final conclusion =
        ContentRepository.instance.chapterNote(widget.bookId, widget.chapter);

    return OceanGlassScaffold(
      animationsEnabled: anim,
      isDark: isDark,
      appBar: AppBar(
        title: Text('${book.nameIn(lang)} ${widget.chapter}',
            style: TextStyle(color: primaryText, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: primaryAccent),
        actions: [
          IconButton(
            tooltip: loc.t('previousChapter'),
            icon: const Icon(Icons.chevron_left),
            onPressed: widget.chapter > 1 ? _goToChapter(widget.chapter - 1) : null,
          ),
          IconButton(
            tooltip: loc.t('playChapter'),
            icon: Icon(AudioBibleService.instance.speaking
                ? Icons.stop_circle
                : Icons.play_circle),
            onPressed: () => _togglePlayChapter(lang),
          ),
          IconButton(
            tooltip: loc.t('nextChapter'),
            icon: const Icon(Icons.chevron_right),
            onPressed: widget.chapter < book.chapterCount
                ? _goToChapter(widget.chapter + 1)
                : null,
          ),
          IconButton(
            tooltip: loc.t('selectBook'),
            icon: const Icon(Icons.menu_book),
            onPressed: _openBibleLocationPicker,
          ),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 100),
          _fontZoomControls(context, loc, isDark, primaryAccent, primaryText),
          Expanded(
            child: FutureBuilder<Map<AppLanguage, List<String>>>(
              future: _allFuture,
              builder: (context, snap) {
                if (!snap.hasData) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(color: primaryAccent),
                        const SizedBox(height: 12),
                        Text(loc.t('loadingBible'),
                            style: TextStyle(color: secondaryText)),
                      ],
                    ),
                  );
                }
                final all = snap.data!;
                final verses = all[lang] ?? const <String>[];
                if (widget.initialVerse != null &&
                    !_initialVerseScrollStarted) {
                  _initialVerseScrollStarted = true;
                  for (var index = 0; index < verses.length; index++) {
                    _verseKeys.putIfAbsent(index, () => GlobalKey());
                  }
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    unawaited(_scrollToInitialVerse(verses, all));
                  });
                }
                return Listener(
                  onPointerDown: _onReaderPointerDown,
                  onPointerMove: _onReaderPointerMove,
                  onPointerUp: _onReaderPointerEnd,
                  onPointerCancel: _onReaderPointerEnd,
                  child: ListView.builder(
                    controller: _readerScrollController,
                    padding: const EdgeInsets.only(bottom: 80),
                    itemCount: verses.length + 2,
                    itemBuilder: (context, i) {
                      if (i == 0) {
                        return _header(
                            context, loc, lang, book, photo, photoKey, isDark, anim, primaryText, secondaryText, primaryAccent);
                      }
                      if (i == verses.length + 1) {
                        return _footer(
                            context, loc, lang, book, conclusion, isDark, anim, primaryText, secondaryText, primaryAccent);
                      }
                      final vIndex = i - 1;
                      final vKey = widget.initialVerse == null
                          ? null
                          : _verseKeys[vIndex];
                      return _verseTile(
                        context,
                        loc,
                        lang,
                        vIndex,
                        verses[vIndex],
                        all,
                        isDark,
                        primaryAccent,
                        primaryText,
                        secondaryText,
                        tileKey: vKey,
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _header(BuildContext context, AppLocalizations loc,
      AppLanguage lang, BibleBook book, String? photo, String photoKey, bool isDark, bool anim, Color primaryText, Color secondaryText, Color primaryAccent) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: GlassCard(
        animationsEnabled: anim,
        isDark: isDark,
        opacityOverride: 0.8,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              settings.trilingual
                  ? '${book.nameIn(AppLanguage.en)} · ${book.nameIn(AppLanguage.hi)} · ${book.nameIn(AppLanguage.pa)} — ${loc.t('chapter')} ${widget.chapter}'
                  : '${book.nameIn(lang)} — ${loc.t('chapter')} ${widget.chapter}',
              style: TextStyle(color: primaryText, fontWeight: FontWeight.bold, fontSize: 18),
            ),
            if (photo != null) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.asset(photo, fit: BoxFit.cover, height: 160,
                    width: double.infinity,
                    errorBuilder: (c, e, s) => Container(
                          height: 160,
                          width: double.infinity,
                          color: isDark ? Colors.black45 : Colors.grey[200],
                          alignment: Alignment.center,
                          child: Icon(Icons.image_not_supported,
                              size: 42,
                              color: primaryAccent),
                        )),
              ),
              const SizedBox(height: 6),
              Text(loc.t('chapterPhoto'),
                  style: TextStyle(color: secondaryText, fontSize: 12)),
            ],
            const SizedBox(height: 10),
            Text(loc.t('tapVerseHint'),
                style: TextStyle(color: primaryAccent, fontSize: 12, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  Widget _footer(BuildContext context, AppLocalizations loc, AppLanguage lang,
      BibleBook book, Trilingual? conclusion, bool isDark, bool anim, Color primaryText, Color secondaryText, Color primaryAccent) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          if (conclusion != null)
            GlassCard(
              animationsEnabled: anim,
              isDark: isDark,
              opacityOverride: 0.8,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Icon(Icons.summarize, color: primaryAccent),
                    const SizedBox(width: 8),
                    Text(loc.t('chapterConclusion'),
                        style: TextStyle(color: primaryText, fontWeight: FontWeight.bold, fontSize: 16)),
                  ]),
                  const SizedBox(height: 10),
                  Text(conclusion.inLang(lang),
                      style: TextStyle(color: primaryText, height: 1.5, fontSize: 15)),
                ],
              ),
            ),
          const SizedBox(height: 16),
          if (widget.chapter < book.chapterCount)
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.chevron_right),
                label: Text('${loc.t('nextChapter')} (${widget.chapter + 1})', style: const TextStyle(fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryAccent,
                  foregroundColor: isDark ? OceanGlassTheme.darkBgStart : Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _goToChapter(widget.chapter + 1),
              ),
            ),
        ],
      ),
    );
  }

  Widget _verseTile(BuildContext context, AppLocalizations loc,
      AppLanguage lang, int vIndex, String text,
      Map<AppLanguage, List<String>> all,
      bool isDark, Color primaryAccent, Color primaryText, Color secondaryText,
      {Key? tileKey}) {
    final ref = VerseRef(widget.bookId, widget.chapter, vIndex + 1);
    final key = ref.key;
    final style = settings.verseStyles[key];
    final hl = settings.highlights[key];
    final font =
        (style != null && style.fontIndex >= 0 && style.fontIndex < verseFonts.length)
            ? verseFonts[style.fontIndex]
            : null;
    final vColor = style?.color;
    final isPlaying = _playingVerse == vIndex;

    return GestureDetector(
      key: tileKey,
      onTap: () => _showVerseSheet(context, loc, lang, ref, text, isDark, primaryAccent, primaryText, secondaryText),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isPlaying
              ? primaryAccent.withValues(alpha: 0.25)
              : hl != null
                  ? Color(hl).withValues(alpha: 0.4)
                  : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: isPlaying ? Border.all(color: primaryAccent.withValues(alpha: 0.5)) : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: '${vIndex + 1} ',
                    style: TextStyle(
                      fontSize: _readerFontSize * 0.72,
                      fontWeight: FontWeight.bold,
                      color: primaryAccent,
                      fontFamily: font?.family,
                      fontFamilyFallback: font?.fallback ?? scriptFallbacks,
                    ),
                  ),
                  TextSpan(
                    text: text,
                    style: TextStyle(
                      fontSize: _readerFontSize,
                      height: 1.6,
                      color: vColor != null
                          ? Color(vColor)
                          : primaryText,
                      fontFamily: font?.family,
                      fontFamilyFallback: font?.fallback ?? scriptFallbacks,
                    ),
                  ),
                ],
              ),
            ),
            if (settings.trilingual)
              ...AppLanguage.values.where((l) => l != lang).map((l) {
                final others = all[l];
                final t = (others != null && vIndex < others.length)
                    ? others[vIndex]
                    : '';
                if (t.isEmpty) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    t,
                    style: TextStyle(
                      fontSize: _readerFontSize * 0.85,
                      height: 1.5,
                      fontFamilyFallback: scriptFallbacks,
                      color: secondaryText,
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  void _showVerseSheet(BuildContext context, AppLocalizations loc,
      AppLanguage lang, VerseRef ref, String text, bool isDark, Color primaryAccent, Color primaryText, Color secondaryText) {
    final key = ref.key;
    final repo = BibleRepository.instance;
    final note = ContentRepository.instance.verseNote(key);
    final audio = AudioBibleService.instance;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? const Color(0xFF061A2B) : Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (sheetContext) {
        final sheetLoc = LocalizationScope.of(sheetContext);
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            final style = settings.verseStyles[key];
            return Padding(
              padding: EdgeInsets.only(
                  bottom: MediaQuery.of(sheetContext).viewInsets.bottom),
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              repo.displayRef(lang, ref),
                              style: TextStyle(color: primaryText, fontWeight: FontWeight.bold, fontSize: 18),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close),
                            color: secondaryText,
                            onPressed: () => Navigator.pop(sheetContext),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(text,
                          style: TextStyle(color: primaryText, fontSize: 16, height: 1.5)),
                      if (note != null) ...[
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: primaryAccent.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: primaryAccent.withValues(alpha: 0.2)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(children: [
                                Icon(Icons.lightbulb,
                                    size: 18,
                                    color: primaryAccent),
                                const SizedBox(width: 8),
                                Text(
                                    '${sheetLoc.t('verseNote')} — ${sheetLoc.t('todaySituation')}',
                                    style: TextStyle(
                                        color: primaryText,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14)),
                              ]),
                              const SizedBox(height: 6),
                              Text(note.inLang(lang),
                                  style: TextStyle(color: primaryText, fontSize: 14, height: 1.45)),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          _sheetButton(sheetLoc.t('playVerse'), Icons.play_arrow, primaryAccent, isDark, () {
                            audio.setLanguage(lang).then((ok) {
                              if (!ok && context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                        content: Text(
                                            sheetLoc.t('voiceNotAvailable'))));
                              }
                              audio.speak(
                                  '${ref.verse}. $text');
                            });
                          }),
                          _sheetButton(sheetLoc.t('copyVerse'), Icons.copy, primaryAccent, isDark, () {
                            Clipboard.setData(ClipboardData(
                                text:
                                    '${repo.displayRef(lang, ref)} — $text'));
                            ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(sheetLoc.t('copied'))));
                          }),
                          _sheetButton(
                              settings.isBookmarked(key)
                                  ? sheetLoc.t('removeBookmark')
                                  : sheetLoc.t('bookmark'),
                              settings.isBookmarked(key)
                                  ? Icons.bookmark_remove
                                  : Icons.bookmark_add,
                              primaryAccent, isDark,
                              () {
                            settings.toggleBookmark(key);
                            setSheetState(() {});
                          }),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Text(sheetLoc.t('selectFont'),
                          style: TextStyle(color: primaryText, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: List.generate(verseFonts.length, (i) {
                          final f = verseFonts[i];
                          final selected = style?.fontIndex == i;
                          return ChoiceChip(
                            label: Text('Aa ${sheetLoc.t(f.nameKey)}',
                                style: TextStyle(
                                    fontFamily: f.family,
                                    fontFamilyFallback: f.fallback)),
                            selected: selected,
                            selectedColor: primaryAccent,
                            labelStyle: TextStyle(color: selected ? (isDark ? OceanGlassTheme.darkBgStart : Colors.white) : primaryText),
                            onSelected: (_) {
                              settings.setVerseFont(key, i);
                              setSheetState(() {});
                            },
                          );
                        }),
                      ),
                      const SizedBox(height: 24),
                      Text(sheetLoc.t('color'),
                          style: TextStyle(color: primaryText, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          for (final c in verseColors)
                            GestureDetector(
                              onTap: () {
                                settings.setVerseColor(key, c);
                                settings.setHighlight(key, c);
                                setSheetState(() {});
                              },
                              child: Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: Color(c),
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white24, width: 1),
                                  boxShadow: style?.color == c ? [BoxShadow(color: Color(c).withValues(alpha: 0.5), blurRadius: 6)] : null,
                                ),
                                child: style?.color == c
                                    ? const Icon(Icons.check,
                                        size: 20, color: Colors.black54)
                                    : null,
                              ),
                            ),
                          const SizedBox(width: 8),
                          ActionChip(
                            label: Text(sheetLoc.t('clearVerseStyle')),
                            onPressed: () {
                              settings.clearVerseStyle(key);
                              settings.setHighlight(key, null);
                              setSheetState(() {});
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _sheetButton(String label, IconData icon, Color accent, bool isDark, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: accent.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: accent.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: accent),
            const SizedBox(width: 8),
            Text(label, style: TextStyle(color: accent, fontWeight: FontWeight.bold, fontSize: 13)),
          ],
        ),
      ),
    );
  }

  void Function()? _goToChapter(int ch) {
    return () {
      settings.setLastRead(widget.bookId, ch);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ReaderScreen(
              settings: settings, bookId: widget.bookId, chapter: ch),
        ),
      );
    };
  }

  Future<void> _openBibleLocationPicker() async {
    final selected = await showBibleLocationPicker(
      context,
      settings: settings,
      initialBookId: widget.bookId,
      initialChapter: widget.chapter,
    );
    if (selected == null || !mounted) return;

    settings.setLastRead(selected.book, selected.chapter);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ReaderScreen(
          settings: settings,
          bookId: selected.book,
          chapter: selected.chapter,
          initialVerse: selected.verse,
        ),
      ),
    );
  }

  Future<void> _togglePlayChapter(AppLanguage lang) async {
    final audio = AudioBibleService.instance;
    if (audio.speaking) {
      await audio.stop();
      if (mounted) {
        setState(() => _playingVerse = -1);
      }
      return;
    }
    final ok = await audio.setLanguage(lang);
    if (!mounted) return;
    final loc = LocalizationScope.of(context);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(loc.t('voiceNotAvailable'))));
    }
    final verses =
        await BibleRepository.instance.chapter(lang, widget.bookId, widget.chapter);
    await audio.speakVerses(verses, onVerse: (i) {
      if (mounted) setState(() => _playingVerse = i);
    });
  }
}
