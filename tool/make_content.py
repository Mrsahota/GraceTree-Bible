#!/usr/bin/env python3
"""Assemble all trilingual content assets into assets/content/*.json.

en strings are literal; hi strings are romanized Hindi and pa strings are
romanized Punjabi — both are transliterated to Devanagari / Gurmukhi here.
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


PA_BIBLE = "".join(chr(c) for c in [0x0A2C, 0x0A3E, 0x0A08, 0x0A2C, 0x0A32])  # "Bibal" (corpus-exact)


def tri(entry):
    """{'en':..., 'hi': roman, 'pa': roman} -> {'en':..., 'hi': Devanagari, 'pa': Gurmukhi}"""
    return {
        "en": entry["en"],
        "hi": to_deva(entry["hi"]),
        "pa": to_gur(entry["pa"]).replace("{BAIBAL}", PA_BIBLE),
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
    topics = []
    for t in TOPICS:
        topics.append({
            "id": t["id"],
            "title": tri(t["title"]),
            "body": tri(t["body"]),
            "verses": t["verses"],
        })
    dump("topics.json", {"topics": topics})
    dump("daily.json", {"verses": DAILY_VERSES})


if __name__ == "__main__":
    main()
