#!/usr/bin/env python3
"""Build the offline Bible data assets for Grace Tree Bible.

Sources (downloaded beforehand, see README):
  * English:  thiagobodruk/bible  json/en_kjv.json      (King James Version, public domain)
  * Hindi:    FreeBiblesIndia/Hindi_Bible   usfm/*.usfm  (CC BY-SA 4.0)
  * Punjabi:  FreeBiblesIndia/Punjabi_Bible usfm/*.usfm  (CC BY-SA 4.0, rev. of PD Punjabi Bible 1945)

Usage:  python3 tool/build_bible_data.py <source_dir>
where <source_dir> contains:  en_kjv.json, hindi/usfm/*.usfm, punjabi/usfm/*.usfm
Outputs assets/bible/{books,en,hi,pa}.json
"""
import json
import os
import re
import sys

BOOK_IDS = [
    "GEN", "EXO", "LEV", "NUM", "DEU", "JOS", "JDG", "RUT", "1SA", "2SA",
    "1KI", "2KI", "1CH", "2CH", "EZR", "NEH", "EST", "JOB", "PSA", "PRO",
    "ECC", "SNG", "ISA", "JER", "LAM", "EZK", "DAN", "HOS", "JOL", "AMO",
    "OBA", "JON", "MIC", "NAM", "HAB", "ZEP", "HAG", "ZEC", "MAL",
    "MAT", "MRK", "LUK", "JHN", "ACT", "ROM", "1CO", "2CO", "GAL", "EPH",
    "PHP", "COL", "1TH", "2TH", "1TI", "2TI", "TIT", "PHM", "HEB", "JAS",
    "1PE", "2PE", "1JN", "2JN", "3JN", "JUD", "REV",
]

EN = {
    "GEN": ("Genesis", "Gen"), "EXO": ("Exodus", "Exo"), "LEV": ("Leviticus", "Lev"),
    "NUM": ("Numbers", "Num"), "DEU": ("Deuteronomy", "Deut"), "JOS": ("Joshua", "Josh"),
    "JDG": ("Judges", "Judg"), "RUT": ("Ruth", "Ruth"), "1SA": ("1 Samuel", "1Sam"),
    "2SA": ("2 Samuel", "2Sam"), "1KI": ("1 Kings", "1Kgs"), "2KI": ("2 Kings", "2Kgs"),
    "1CH": ("1 Chronicles", "1Chr"), "2CH": ("2 Chronicles", "2Chr"), "EZR": ("Ezra", "Ezra"),
    "NEH": ("Nehemiah", "Neh"), "EST": ("Esther", "Esth"), "JOB": ("Job", "Job"),
    "PSA": ("Psalms", "Ps"), "PRO": ("Proverbs", "Prov"), "ECC": ("Ecclesiastes", "Eccl"),
    "SNG": ("Song of Solomon", "Song"), "ISA": ("Isaiah", "Isa"), "JER": ("Jeremiah", "Jer"),
    "LAM": ("Lamentations", "Lam"), "EZK": ("Ezekiel", "Ezek"), "DAN": ("Daniel", "Dan"),
    "HOS": ("Hosea", "Hos"), "JOL": ("Joel", "Joel"), "AMO": ("Amos", "Amos"),
    "OBA": ("Obadiah", "Obad"), "JON": ("Jonah", "Jonah"), "MIC": ("Micah", "Mic"),
    "NAM": ("Nahum", "Nah"), "HAB": ("Habakkuk", "Hab"), "ZEP": ("Zephaniah", "Zeph"),
    "HAG": ("Haggai", "Hag"), "ZEC": ("Zechariah", "Zech"), "MAL": ("Malachi", "Mal"),
    "MAT": ("Matthew", "Matt"), "MRK": ("Mark", "Mark"), "LUK": ("Luke", "Luke"),
    "JHN": ("John", "John"), "ACT": ("Acts", "Acts"), "ROM": ("Romans", "Rom"),
    "1CO": ("1 Corinthians", "1Cor"), "2CO": ("2 Corinthians", "2Cor"), "GAL": ("Galatians", "Gal"),
    "EPH": ("Ephesians", "Eph"), "PHP": ("Philippians", "Phil"), "COL": ("Colossians", "Col"),
    "1TH": ("1 Thessalonians", "1Thess"), "2TH": ("2 Thessalonians", "2Thess"),
    "1TI": ("1 Timothy", "1Tim"), "2TI": ("2 Timothy", "2Tim"), "TIT": ("Titus", "Titus"),
    "PHM": ("Philemon", "Phlm"), "HEB": ("Hebrews", "Heb"), "JAS": ("James", "Jas"),
    "1PE": ("1 Peter", "1Pet"), "2PE": ("2 Peter", "2Pet"), "1JN": ("1 John", "1John"),
    "2JN": ("2 John", "2John"), "3JN": ("3 John", "3John"), "JUD": ("Jude", "Jude"),
    "REV": ("Revelation", "Rev"),
}

# USFM markers whose following text must be dropped (headings, outlines, meta)
SKIP_MARKERS = {
    "id", "ide", "usfm", "sts", "rem", "h", "toc1", "toc2", "toc3", "mt", "mt1",
    "mt2", "ms", "ms1", "ms2", "mr", "s", "s1", "s2", "s3", "sp", "ip", "ipi",
    "io", "io1", "io2", "io3", "iot", "is", "is1", "is2", "iex", "r", "cl",
    "cls", "cd", "lit", "fig", "va", "ca", "cp", "pubdate", "publisher", "pro",
    "w", "wg", "wh", "rb", "px", "qa", "nb",
}

BLOCK_RE = re.compile(r"\\(?:f|x|bdit)\b.*?\\(?:f|x|bdit)\*", re.DOTALL)
TOKEN_RE = re.compile(r"(\\[a-zA-Z][a-zA-Z0-9]*\*?)")


def parse_usfm(path):
    """Return (toc1, toc3, {chapter: {verse: text}})."""
    with open(path, encoding="utf-8") as fh:
        raw = fh.read()
    raw = BLOCK_RE.sub(" ", raw)
    toc1 = toc3 = ""
    m = re.search(r"^\\toc1\s+(.+)$", raw, re.MULTILINE)
    if m:
        toc1 = m.group(1).strip()
    m = re.search(r"^\\toc3\s+(.+)$", raw, re.MULTILINE)
    if m:
        toc3 = m.group(1).strip()

    chapters = {}
    chapter = None
    verse = None
    skip = True
    expect = None  # 'c' or 'v'
    for tok in TOKEN_RE.split(raw):
        if not tok:
            continue
        if tok.startswith("\\"):
            marker = tok[1:].rstrip("*").lower()
            if marker == "c":
                expect = "c"
                skip = False
            elif marker == "v":
                expect = "v"
                skip = False
            elif marker in SKIP_MARKERS:
                skip = True
            else:
                skip = False  # \p \q1 \m \wj \it \add ... keep their text
            verse = None if marker in ("c",) else verse
            if marker == "c":
                verse = None
        else:
            text = tok
            if expect == "c":
                mnum = re.match(r"\s*(\d+)\s*(.*)$", text, re.DOTALL)
                if mnum:
                    chapter = int(mnum.group(1))
                    chapters.setdefault(chapter, {})
                expect = None
                continue
            if expect == "v":
                mnum = re.match(r"\s*(\d+)(?:-\d+)?[a-z]?\s*(.*)$", text, re.DOTALL)
                if mnum and chapter is not None:
                    verse = int(mnum.group(1))
                    chapters[chapter].setdefault(verse, "")
                    rest = mnum.group(2)
                    if rest:
                        chapters[chapter][verse] = (chapters[chapter][verse] + " " + rest).strip()
                expect = None
                continue
            if skip or chapter is None or verse is None:
                continue
            chapters[chapter][verse] = (chapters[chapter].get(verse, "") + " " + text).strip()
    # normalize
    out = {}
    for c, verses in chapters.items():
        if c <= 0 or not verses:
            continue
        maxv = max(verses)
        out[c] = [re.sub(r"\s+", " ", verses.get(v, "")).strip() for v in range(1, maxv + 1)]
    return toc1, toc3, out


def main():
    src = sys.argv[1] if len(sys.argv) > 1 else "/tmp/bible_src"
    out_dir = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "bible")
    os.makedirs(out_dir, exist_ok=True)

    # ---- English (KJV, public domain) ----
    with open(os.path.join(src, "en_kjv.json"), encoding="utf-8") as fh:
        kjv = json.load(fh)
    assert len(kjv) == 66, f"KJV has {len(kjv)} books"
    en_books = {BOOK_IDS[i]: b["chapters"] for i, b in enumerate(kjv)}

    # ---- Hindi & Punjabi (USFM) ----
    def load_lang(sub):
        usfm_dir = os.path.join(src, sub, "usfm")
        files = sorted(f for f in os.listdir(usfm_dir) if f.endswith(".usfm"))
        assert len(files) == 66, f"{sub}: {len(files)} files"
        books, names, abbrs = {}, {}, {}
        for i, fn in enumerate(files):
            toc1, toc3, chapters = parse_usfm(os.path.join(usfm_dir, fn))
            bid = BOOK_IDS[i]
            books[bid] = [chapters[c] for c in sorted(chapters)]
            names[bid] = toc1 or EN[bid][0]
            abbrs[bid] = toc3 or EN[bid][1]
        return books, names, abbrs

    hi_books, hi_names, hi_abbrs = load_lang("hindi")
    pa_books, pa_names, pa_abbrs = load_lang("punjabi")

    # ---- write text files ----
    def dump(name, version, license_, books):
        payload = {"version": version, "license": license_, "books": books}
        with open(os.path.join(out_dir, name), "w", encoding="utf-8") as fh:
            json.dump(payload, fh, ensure_ascii=False, separators=(",", ":"))

    dump("en.json", "King James Version (KJV)", "Public Domain", en_books)
    dump("hi.json", "Hindi Bible (Indian Revised Version, FreeBiblesIndia)", "CC BY-SA 4.0", hi_books)
    dump("pa.json", "Punjabi Bible (Indian Revised Version, FreeBiblesIndia)", "CC BY-SA 4.0", pa_books)

    # ---- books metadata (names in all languages) ----
    books_meta = []
    for i, bid in enumerate(BOOK_IDS):
        books_meta.append({
            "id": bid,
            "testament": "OT" if i < 39 else "NT",
            "chapters": len(en_books[bid]),
            "name": {"en": EN[bid][0], "hi": hi_names[bid], "pa": pa_names[bid]},
            "abbr": {"en": EN[bid][1], "hi": hi_abbrs[bid], "pa": pa_abbrs[bid]},
        })
    with open(os.path.join(out_dir, "books.json"), "w", encoding="utf-8") as fh:
        json.dump({"books": books_meta}, fh, ensure_ascii=False, indent=1)

    # ---- report ----
    for lang, books in (("en", en_books), ("hi", hi_books), ("pa", pa_books)):
        verses = sum(len(c) for b in books.values() for c in b)
        print(f"{lang}: {verses} verses, {sum(len(b) for b in books.values())} chapters")
    diffs = [(bid, sum(len(c) for c in en_books[bid]), sum(len(c) for c in hi_books[bid]),
              sum(len(c) for c in pa_books[bid])) for bid in BOOK_IDS]
    bad = [d for d in diffs if not (d[1] == d[2] == d[3])]
    print("verse-count mismatches (en/hi/pa):", bad if bad else "none")
    sizes = {f: os.path.getsize(os.path.join(out_dir, f)) for f in os.listdir(out_dir)}
    print("sizes:", {k: f"{v/1e6:.1f}MB" for k, v in sizes.items()})


if __name__ == "__main__":
    main()
