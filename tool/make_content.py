#!/usr/bin/env python3
"""Assemble all trilingual content assets into assets/content/*.json.

All hi/pa strings in tool/content/*.py are ROMANIZED (pure ASCII) and are
transliterated here to Devanagari / Gurmukhi. {BIBAL} is replaced with the
corpus-exact word for "Bible" in each script.
"""
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from devanagari import transliterate as to_deva
from gurmukhi import transliterate as to_gur
from content.ui import UI
from content.verse_notes import VERSE_NOTES
from content.chapter_notes import CHAPTER_NOTES
from content.book_notes import BOOK_NOTES
from content.topics import TOPICS, DAILY_VERSES

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "content")
os.makedirs(OUT, exist_ok=True)

# Corpus-exact words for "Bible":
#   Punjabi (Gurmukhi, as used in the Punjabi IRV): baibal
HI_BIBLE = "".join(chr(c) for c in [0x092C, 0x093E, 0x0907, 0x092C, 0x093F, 0x0932])
PA_BIBLE = "".join(chr(c) for c in [0x0A2C, 0x0A3E, 0x0A08, 0x0A2C, 0x0A32])
TREE_HI = "".join(chr(c) for c in [0x91F, 0x94D, 0x930, 0x940])   # ट्री
TREE_PA = "".join(chr(c) for c in [0x0A1F, 0x0A30, 0x0A40])       # ਟਰੀ


def tri(entry):
    """{'en','hi'(roman),'pa'(roman)} -> {'en','hi'(Devanagari),'pa'(Gurmukhi)}"""
    return {
        "en": entry["en"],
        "hi": to_deva(entry["hi"]).replace("{BIBAL}", HI_BIBLE).replace("{TREE}", TREE_HI),
        "pa": to_gur(entry["pa"]).replace("{BIBAL}", PA_BIBLE).replace("{TREE}", TREE_PA),
    }


def dump(name, payload):
    path = os.path.join(OUT, name)
    with open(path, "w", encoding="utf-8") as fh:
        json.dump(payload, fh, ensure_ascii=False, indent=1)
    print(f"wrote {name} ({os.path.getsize(path)//1024} KB)")


def main():
    dump("ui_strings.json", {k: tri(v) for k, v in UI.items()})
    dump("verse_notes.json", {k: tri(v) for k, v in VERSE_NOTES.items()})
    dump("chapter_notes.json", {k: tri(v) for k, v in CHAPTER_NOTES.items()})
    dump("book_notes.json", {k: tri(v) for k, v in BOOK_NOTES.items()})
    topics = [
        {
            "id": t["id"],
            "title": tri(t["title"]),
            "body": tri(t["body"]),
            "verses": t["verses"],
        }
        for t in TOPICS
    ]
    dump("topics.json", {"topics": topics})
    # 365 daily verses: tile the pool so every day of the year has one.
    pool = DAILY_VERSES
    daily = [pool[i % len(pool)] for i in range(365)]
    dump("daily.json", {"verses": daily})


if __name__ == "__main__":
    main()
