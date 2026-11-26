# Grace Tree Bible 🌳

**A trilingual (English · हिंदी · Deutsch Punjabi) offline study Bible for iOS & Android (Play Store / App Store).**

One app, three languages — every screen, note and verse works in **English, Hindi and Punjabi**, completely **offline** (no internet needed at runtime).

## Features

- 📖 **Full Bible offline in 3 languages**
  - English: **King James Version (KJV)** — public domain
  - Hindi: **Hindi Bible (Indian Revised Version)** — CC BY-SA 4.0 (FreeBiblesIndia)
  - Punjabi: **Punjabi Bible (IRV, rev. of the public-domain Punjabi Bible 1945)** — CC BY-SA 4.0 (FreeBiblesIndia)
  - 66 books · 1,189 chapters · 31,102+ verses per language, bundled in `assets/bible/`
- 🗂 **Book → chapter → verse navigation in all languages**: grid of book abbreviations *and* a list of full book names (searchable), Old/New Testament tabs, chapter grid
- 📝 **Verse-to-verse notes** explaining key verses for **today's situations** (38 curated verses × 3 languages)
- 🧾 **Chapter-to-chapter conclusions** (key chapter of every book) + **book study notes** for all 66 books, in all languages
- 🎨 **Per-verse manual font & color**: tap any verse and choose from 9 bundled open fonts (incl. Devanagari & Gurmukhi script fonts) and 10 colors; plus verse **highlights** and **bookmarks** — all saved offline
- 🌳 **First page in proper tree themes**: the grace tree hero + 8 color themes and 8 procedural tree wallpapers (live preview picker)
- 🔊 **Audio Bible in all languages**: offline text-to-speech (en-IN / hi-IN / pa-IN) — play a single verse or a whole chapter with verse highlighting
- 🖼 **Chapter photos**: illustrated "situation of the chapter" cards for key chapters (Genesis 1, Exodus 20, Psalm 23, John 3:16's chapter, Revelation 21 …)
- 📅 **Daily verse** in all languages (30-day rotation), with read-in-context, copy and audio
- 📚 **Study topics** in all languages (peace, anxiety, relationships, money, forgiveness, hope, prayer, healing, purpose, courage …) with related verse links
- ⚙️ Settings: language, Bible versions/licenses, text size, clear marks, reset — persisted offline (shared_preferences)

## Run / show the app

```bash
# 1. install Flutter (stable) and accept licenses
flutter doctor

# 2. get packages (needs internet once)
flutter pub get

# 3. run on a connected device / emulator
flutter run                 # pick device with `flutter devices`

# or run in the browser (great for a quick preview)
flutter run -d chrome       # or: flutter run -d web-server -d 8080 --web-hostname 0.0.0.0

# build release artifacts
flutter build apk --release            # Android / Play Store (app bundle: flutter build appbundle)
flutter build ios --release            # iOS / App Store (needs macOS + Xcode)
flutter build web --release            # web / PWA
```

> The app needs **no internet at runtime** — Bible texts, notes, topics, fonts and images are all bundled assets.

## Tests

```bash
flutter test
```

## Project layout

```
lib/
  main.dart                      app entry, loads strings/settings/data, theme wiring
  src/l10n/app_localizations.dart  AppLanguage (en/hi/pa) + AppStrings (assets/content/ui_strings.json)
  src/models/bible.dart            BibleBook, BibleText, VerseRef
  src/data/bible_repository.dart   offline Bible text loading/parsing (assets/bible/*.json)
  src/data/content_repository.dart notes / topics / daily verses (assets/content/*.json)
  src/state/app_settings.dart      language, theme, wallpaper, font size, per-verse styles, highlights, bookmarks
  src/themes/app_theme.dart        8 themes + 8 wallpapers + ThemeData builder
  src/themes/verse_fonts.dart      9 selectable verse fonts + highlight palette
  src/widgets/tree_art.dart        the grace-tree painter (wallpapers, logo, hero)
  src/audio/audio_bible.dart       offline TTS audio Bible (flutter_tts)
  src/screens/                     home, books, chapters, reader, daily verse, topics, themes, settings, audio, about
assets/
  bible/    books.json + en.json (KJV) + hi.json + pa.json + licenses
  content/  ui_strings.json, verse_notes.json, chapter_notes.json, book_notes.json, topics.json, daily.json
  fonts/    10 bundled OFL fonts
  images/   chapter photos + app icon sources
tool/       build_bible_data.py (USFM/KJV -> JSON), make_content.py + content/ (trilingual content, hi/pa via devanagari.py/gurmukhi.py transliterators)
```

## Rebuilding the data assets

```bash
# Bible texts (download the public sources first, see tool/build_bible_data.py header)
python3 tool/build_bible_data.py /path/to/bible_src     # -> assets/bible/*.json
# Trilingual UI strings + notes + topics
python3 tool/make_content.py                             # -> assets/content/*.json
```

## Feature map (vs. project spec)

| Spec section | Status |
|---|---|
| 4 reading modes (EN / HI / PA / All three) | ✅ language switch + "All 3 languages" mode; all screens follow it |
| 66 books, correct names/chapters/verses, KJV + IRV Hindi + IRV Punjabi | ✅ bundled offline JSON; licenses recorded in `assets/bible/licenses/` + About screen (CC BY-SA 4.0, FreeBiblesIndia) |
| Book → chapter → verse navigation, grid + list + search books | ✅ (+ go-to-verse jump, verse-level auto-scroll) |
| Verse study notes, chapter conclusions, book notes, topics (searchable), daily verse (365 days) | ✅ all trilingual; verse notes curated for key verses, every chapter/book covered |
| Audio Bible EN/HI/PA | ✅ device TTS (en-IN/hi-IN/pa-IN with fallback + warning); chapter & verse playback, speed control. Licensed downloadable audio recordings are NOT bundled (licensing) — TTS is the legal offline audio |
| Offline functionality | ✅ 100% offline (bundled assets); no downloads needed |
| Verse fonts/colors per verse, themes incl. dark/golden/sepia, Devanagari+Gurmukhi fonts | ✅ 10 OFL fonts, 8 themes, 8 wallpapers, per-verse font/color/highlight |
| Grace tree home screen + opening animation | ✅ hero artwork (`assets/images/grace_tree_hero.png`), animated splash (light → tree → logo), Settings → Animations toggle, respects system reduced-motion |
| Chapter wallpapers/photos | ✅ 14 chapter photos in reader (with graceful fallback) |
| Bookmarks/favourites, highlights, reading history, continue reading | ✅ + Bookmarks screen + Recently read row |
| Full-text search (offline, all languages in All-mode) | ✅ Search screen |
| Accounts/sync, reading plans, reminders, SQLite | 🔜 roadmap (guest mode fully works offline; sync requires a backend) |

## Publishing to Play Store & App Store

See **`docs/STORE_PUBLISHING.md`** (full checklists: Play Console signing via
`android/key.properties`, app bundle upload, App Store Connect archive/upload,
data-safety "no data collected" answers), **`docs/PRIVACY_POLICY.md`** (offline,
nothing collected — host it and link it in both stores) and
**`docs/STORE_LISTING.md`** (ready-made store listing text in English, Hindi and
Punjabi). Quick commands:

```bash
flutter build appbundle --release   # Play Store upload
flutter build ios --release         # App Store (archive in Xcode)
```

## Licenses

- KJV: **Public Domain**. Hindi & Punjabi Bibles: **CC BY-SA 4.0** © FreeBiblesIndia (see `assets/bible/licenses/`). Fonts: SIL OFL 1.1.
