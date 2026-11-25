/// The manually selectable verse fonts. Bundled in assets/fonts (SIL OFL).
class VerseFont {
  final String family; // font family declared in pubspec.yaml
  final String nameKey; // key into ui_strings.json
  final List<String>? fallback; // script fallback families

  const VerseFont(this.family, this.nameKey, [this.fallback]);
}

/// Fallback chain so Hindi (Devanagari) and Punjabi (Gurmukhi) glyphs always
/// render even when a Latin-only verse font is selected.
const List<String> scriptFallbacks = [
  'GT Devanagari Sans',
  'GT Gurmukhi Sans',
  'GT Sans Fallback',
];

const List<VerseFont> verseFonts = [
  VerseFont('GT Serif', 'fontSerif', scriptFallbacks),
  VerseFont('GT Display', 'fontDisplay', scriptFallbacks),
  VerseFont('GT Sans', 'fontSans', scriptFallbacks),
  VerseFont('GT Mono', 'fontMono', scriptFallbacks),
  VerseFont('GT Hand', 'fontHand', scriptFallbacks),
  VerseFont('GT Devanagari Serif', 'fontDevSerif'),
  VerseFont('GT Devanagari Sans', 'fontDevSans'),
  VerseFont('GT Gurmukhi Serif', 'fontGurSerif'),
  VerseFont('GT Gurmukhi Sans', 'fontGurSans'),
];

/// Highlight / verse color palette offered in the verse bottom sheet.
const List<int> verseColors = [
  0xFFFFF59D, // yellow
  0xFFFFCC80, // orange
  0xFFF8BBD0, // pink
  0xFFE1BEE7, // purple
  0xFFC5CAE9, // indigo
  0xFFB3E5FC, // blue
  0xFFB2DFDB, // teal
  0xFFC8E6C9, // green
  0xFFD7CCC8, // brown
  0xFFEEEEEE, // grey
];
