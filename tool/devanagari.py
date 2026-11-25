#!/usr/bin/env python3
"""Minimal Latin -> Devanagari transliterator for Hindi UI/content strings.

Same controlled-vocabulary approach as tool/gurmukhi.py. In Unicode,
Devanagari matras are stored AFTER the consonant, so the algorithm is simple.
"""

CONSONANTS = {
    "kh": 0x0916, "gh": 0x0918, "ng": 0x0919,
    "ch": 0x091A, "chh": 0x091B, "jh": 0x091D, "ny": 0x091E,
    "th": 0x0925, "dh": 0x0927, "ph": 0x092B, "bh": 0x092D,
    "sh": 0x0936, "ssh": 0x0937,
    "tt": 0x091F, "tth": 0x0920, "dd": 0x0921, "ddh": 0x0922, "nn": 0x0923,
    "k": 0x0915, "g": 0x0917, "c": 0x091A, "j": 0x091C,
    "t": 0x0924, "d": 0x0926, "n": 0x0928,
    "p": 0x092A, "b": 0x092C, "m": 0x092E,
    "y": 0x092F, "r": 0x0930, "l": 0x0932, "v": 0x0935, "w": 0x0935,
    "s": 0x0938, "h": 0x0939, "f": 0x092B, "z": 0x095B, "q": 0x0915, "x": 0x0915,
}
CONS_KEYS = sorted(CONSONANTS, key=len, reverse=True)

# roman -> (independent, matra); matra None = inherent 'a'
VOWELS = {
    "aa": (0x0906, 0x093E),
    "ii": (0x0908, 0x0940),
    "uu": (0x090A, 0x0942),
    "oo": (0x090A, 0x0942),
    "ri": (0x090B, 0x0943),
    "ai": (0x0910, 0x0948),
    "au": (0x0914, 0x094C),
    "a": (0x0905, None),
    "i": (0x0907, 0x093F),
    "u": (0x0909, 0x0941),
    "e": (0x090F, 0x0947),
    "o": (0x0913, 0x094B),
}
VOW_KEYS = sorted(VOWELS, key=len, reverse=True)

EXTRA = {"ng_": 0x0902, "~": 0x0902, "H": 0x0903}  # anusvara / visarga

PUNCT = set(" -.,()'\n/·—!?;:…+")


def transliterate(text: str) -> str:
    out = []
    i, n = 0, len(text)
    word_start = True
    while i < n:
        ch = text[i]
        if ch in PUNCT:
            out.append(ch)
            i += 1
            word_start = ch != "'" and ch != "."
            continue
        if ch == "~":  # anusvara
            if out and ord(out[-1][-1]) >= 0x0900 and ord(out[-1][-1]) <= 0x097F:
                out[-1] = out[-1] + chr(0x0902)
            else:
                out.append(chr(0x0902))
            i += 1
            continue
        matched = next((k for k in CONS_KEYS if text.startswith(k, i)), None)
        if matched:
            cons = chr(CONSONANTS[matched])
            if matched in ("dd", "ddh", "f"):
                cons += chr(0x093C)  # nukta
            i += len(matched)
            vow = next((v for v in VOW_KEYS if text.startswith(v, i)), None)
            if vow:
                ind, matra = VOWELS[vow]
                out.append(cons + (chr(matra) if matra else ""))
                i += len(vow)
            else:
                nxt = next((k for k in CONS_KEYS if text.startswith(k, i)), None)
                if nxt:
                    out.append(cons + chr(0x094D))  # virama: consonant cluster
                else:
                    out.append(cons)  # inherent a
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
    for t in ["baibil", "padhna", "adhyaay", "pad", "ho gaya", "parmeshwar",
              "aaj ka pad", "angrezi", "hindi", "pustak", "buka-mark"]:
        print(t, "->", transliterate(t))
