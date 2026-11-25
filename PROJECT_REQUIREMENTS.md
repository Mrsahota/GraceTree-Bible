# Grace Tree Bible — Project Requirements

A study Bible app for **iOS (App Store) and Android (Play Store)**, in **English, Hindi and Punjabi**, running **fully offline**.

## Requirements (from the original idea)

| # | Requirement | Implementation |
|---|---|---|
| 1 | Book, chapter and verse navigation working properly in all languages | `books_screen` (abbr grid + name list + search, OT/NT tabs) → `chapters_screen` (grid) → `reader_screen`; book names/abbrs localized per language (`assets/bible/books.json`) |
| 2 | Themes, wallpapers; first page in proper tree themes | grace-tree hero on home; 8 themes + 8 procedural tree wallpapers with live preview (`themes_screen`) |
| 3 | Proper grid of book abbreviations and list of book names | grid/list toggle + search on the books screen |
| 4 | Stable English version for India (KJV) + stable Hindi & Punjabi Bibles | KJV (public domain), Hindi IRV & Punjabi IRV (CC BY-SA 4.0, FreeBiblesIndia) bundled offline |
| 5 | Verse-to-verse notes explaining today's situations, in all languages | 38 curated verse notes × en/hi/pa, shown in the verse bottom sheet (`assets/content/verse_notes.json`) |
| 6 | Chapter-to-chapter short conclusion notes, in all languages | key-chapter conclusions for all 66 books + book-level study notes (`chapter_notes.json`, `book_notes.json`) |
| 7 | Every verse can have a different font and color, selected manually | tap a verse → pick 1 of 9 bundled fonts (script fonts included) and 1 of 10 colors; persisted per verse (`verseStyles`) |
| 8 | Audio Bible in all languages | offline TTS (flutter_tts) en-IN/hi-IN/pa-IN; play verse or whole chapter with live verse highlight |
| 9 | Photo per chapter about the chapter's situation (if possible) | illustrated chapter cards for 14 key chapters (`assets/images/chapters/`), themed header otherwise |
| 10 | Offline Bible in all languages | all texts bundled as assets; zero runtime network |
| 11 | Study notes in all languages | book notes + verse notes + chapter conclusions, all trilingual |
| 12 | Study ("sturdy") topics in all languages | 11 topics with related verses (`topics.json`) |
| 13 | Daily verse in all languages | 30-day rotation, localized (`daily.json`) |

## Non-functional

- Platforms: Android (Play Store), iOS (App Store); web build supported for preview.
- 100% offline at runtime; settings persisted locally (shared_preferences).
- Trilingual UI strings loaded from `assets/content/ui_strings.json`.
- Licenses respected & shown in-app (About screen): KJV public domain; Hindi/Punjabi CC BY-SA 4.0 FreeBiblesIndia; fonts SIL OFL.
