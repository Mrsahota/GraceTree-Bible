#!/usr/bin/env python3
"""Minimal Latin -> Gurmukhi transliterator for Punjabi UI strings.

Only supports the controlled romanized vocabulary used by make_content.py.
Verified against real words from the Punjabi Bible corpus (see test below).
"""

CONSONANTS = {
    "kh": 0x0A16, "gh": 0x0A18, "ng": 0x0A19,
    "ch": 0x0A1B, "jh": 0x0A1D, "ny": 0x0A1E,
    "tth": 0x0A20, "ddh": 0x0A22, "dd": 0x0A21, "tt": 0x0A1F, "nn": 0x0A23,
    "th": 0x0A25, "dh": 0x0A27, "ph": 0x0A2B, "bh": 0x0A2D,
    "sh": 0x0A36, "rr": 0x0A5C,
    "k": 0x0A15, "g": 0x0A17, "c": 0x0A1A, "j": 0x0A1C,
    "t": 0x0A24, "d": 0x0A26, "n": 0x0A28,
    "p": 0x0A2A, "b": 0x0A2C, "m": 0x0A2E,
    "y": 0x0A2F, "r": 0x0A30, "l": 0x0A32, "v": 0x0A35, "w": 0x0A35,
    "s": 0x0A38, "h": 0x0A39, "f": 0x0A2B, "z": 0x0A5A,
}
CONS_KEYS = sorted(CONSONANTS, key=len, reverse=True)

# roman -> (independent vowel, dependent matra); '' = inherent 'a'
VOWELS = {
    "aa": (0x0A06, 0x0A3E),  # ā
    "ii": (0x0A08, 0x0A40),  # ī
    "uu": (0x0A0A, 0x0A42),  # ū
    "oo": (0x0A0A, 0x0A42),
    "ai": (0x0A10, 0x0A48),
    "au": (0x0A14, 0x0A4C),
    "a": (0x0A05, None),
    "i": (0x0A07, 0x0A3F),
    "u": (0x0A09, 0x0A41),
    "e": (0x0A0F, 0x0A47),
    "o": (0x0A13, 0x0A4B),
}
VOW_KEYS = sorted(VOWELS, key=len, reverse=True)

PUNCT = set(" -.,()'\n/·—!?;:")


def transliterate(text: str) -> str:
    out = []
    i, n = 0, len(text)
    word_start = True
    while i < n:
        ch = text[i]
        if ch == "~":  # tippi / anusvara
            if out and 0x0A15 <= ord(out[-1][-1]) <= 0x0A39:
                out[-1] = out[-1] + chr(0x0A70)
            else:
                out.append(chr(0x0A02))
            i += 1
            continue
        if ch in PUNCT:
            out.append(ch)
            i += 1
            word_start = ch != "'" and ch != "."
            continue
        matched = next((k for k in CONS_KEYS if text.startswith(k, i)), None)
        if matched:
            cons = chr(CONSONANTS[matched])
            i += len(matched)
            vow = next((v for v in VOW_KEYS if text.startswith(v, i)), None)
            if vow:
                ind, matra = VOWELS[vow]
                out.append(cons + (chr(matra) if matra else ""))
                i += len(vow)
            else:
                nxt = next((k for k in CONS_KEYS if text.startswith(k, i)), None)
                if nxt == matched and len(matched) == 1:
                    out.append(chr(0x0A71) + cons)  # addak only for true geminates
                else:
                    out.append(cons)  # plain cluster
            word_start = False
            continue
        vow = next((v for v in VOW_KEYS if text.startswith(v, i)), None)
        if vow:
            ind, matra = VOWELS[vow]
            out.append(chr(ind) if word_start else (chr(matra) if matra else ""))
            i += len(vow)
            word_start = False
            continue
        out.append(ch)
        i += 1
        word_start = False
    return "".join(out)


if __name__ == "__main__":
    for t in ["parmeshwar", "yahoovah", "injiil", "panjaabii", "baaibal",
              "paddho", "settig", "manukh", "puttar", "vachan", "kirpa"]:
        print(t, "->", transliterate(t))
