#!/usr/bin/env python3
"""
Builds the complete offline SQLite database (assets/db/parishuddha_grandham.db)
for Parishuddha Grandham (పరిశుద్ధ గ్రంథము).

Source: Indian Revised Version (IRV) - Telugu (2019), CC BY-SA 4.0
        Bridge Connectivity Solutions Pvt. Ltd. via eBible.org (tel2017_vpl.zip)

Usage:
  python3 scripts/build_bible_db.py
  python3 scripts/build_bible_db.py --input path/to/tel2017_vpl.zip
  python3 scripts/build_bible_db.py --self-test
"""

import argparse
import os
import re
import sqlite3
import sys
import urllib.request
import zipfile
from pathlib import Path

EBIBLE_VPL_URL = "https://ebible.org/Scriptures/tel2017_vpl.zip"

# Canonical 66 books: (book_num, usfm_code, testament, english_name, telugu_name)
BOOKS_66 = [
    # Old Testament (39)
    (1,  "GEN", "OT", "Genesis",         "ఆదికాండము"),
    (2,  "EXO", "OT", "Exodus",          "నిర్గమకాండము"),
    (3,  "LEV", "OT", "Leviticus",       "లేవీయకాండము"),
    (4,  "NUM", "OT", "Numbers",         "సంఖ్యాకాండము"),
    (5,  "DEU", "OT", "Deuteronomy",     "ద్వితీయోపదేశకాండము"),
    (6,  "JOS", "OT", "Joshua",          "యెహోషువ"),
    (7,  "JDG", "OT", "Judges",          "న్యాయాధిపతులు"),
    (8,  "RUT", "OT", "Ruth",            "రూతు"),
    (9,  "1SA", "OT", "1 Samuel",        "1 సమూయేలు"),
    (10, "2SA", "OT", "2 Samuel",        "2 సమూయేలు"),
    (11, "1KI", "OT", "1 Kings",         "1 రాజులు"),
    (12, "2KI", "OT", "2 Kings",         "2 రాజులు"),
    (13, "1CH", "OT", "1 Chronicles",    "1 దినవృత్తాంతములు"),
    (14, "2CH", "OT", "2 Chronicles",    "2 దినవృత్తాంతములు"),
    (15, "EZR", "OT", "Ezra",            "ఎజ్రా"),
    (16, "NEH", "OT", "Nehemiah",        "నెహెమ్యా"),
    (17, "EST", "OT", "Esther",          "ఎస్తేరు"),
    (18, "JOB", "OT", "Job",             "యోబు"),
    (19, "PSA", "OT", "Psalms",          "కీర్తనలు"),
    (20, "PRO", "OT", "Proverbs",        "సామెతలు"),
    (21, "ECC", "OT", "Ecclesiastes",    "ప్రసంగి"),
    (22, "SNG", "OT", "Song of Solomon", "పరమగీతము"),
    (23, "ISA", "OT", "Isaiah",          "యెషయా"),
    (24, "JER", "OT", "Jeremiah",        "యిర్మీయా"),
    (25, "LAM", "OT", "Lamentations",    "విలాపవాక్యములు"),
    (26, "EZK", "OT", "Ezekiel",         "యెహెజ్కేలు"),
    (27, "DAN", "OT", "Daniel",          "దానియేలు"),
    (28, "HOS", "OT", "Hosea",           "హోషేయ"),
    (29, "JOL", "OT", "Joel",            "యోవేలు"),
    (30, "AMO", "OT", "Amos",            "ఆమోసు"),
    (31, "OBA", "OT", "Obadiah",         "ఓబద్యా"),
    (32, "JON", "OT", "Jonah",           "యోనా"),
    (33, "MIC", "OT", "Micah",           "మీకా"),
    (34, "NAM", "OT", "Nahum",           "నహూము"),
    (35, "HAB", "OT", "Habakkuk",        "హబక్కూకు"),
    (36, "ZEP", "OT", "Zephaniah",       "జెఫన్యా"),
    (37, "HAG", "OT", "Haggai",          "హగ్గయి"),
    (38, "ZEC", "OT", "Zechariah",       "జెకర్యా"),
    (39, "MAL", "OT", "Malachi",         "మలాకీ"),
    # New Testament (27)
    (40, "MAT", "NT", "Matthew",         "మత్తయి"),
    (41, "MRK", "NT", "Mark",            "మార్కు"),
    (42, "LUK", "NT", "Luke",            "లూకా"),
    (43, "JHN", "NT", "John",            "యోహాను"),
    (44, "ACT", "NT", "Acts",            "అపొస్తలుల కార్యములు"),
    (45, "ROM", "NT", "Romans",          "రోమీయులకు"),
    (46, "1CO", "NT", "1 Corinthians",   "1 కొరింథీయులకు"),
    (47, "2CO", "NT", "2 Corinthians",   "2 కొరింథీయులకు"),
    (48, "GAL", "NT", "Galatians",       "గలతీయులకు"),
    (49, "EPH", "NT", "Ephesians",       "ఎఫెసీయులకు"),
    (50, "PHP", "NT", "Philippians",     "ఫిలిప్పీయులకు"),
    (51, "COL", "NT", "Colossians",      "కొలొస్సయులకు"),
    (52, "1TH", "NT", "1 Thessalonians", "1 థెస్సలొనీకయులకు"),
    (53, "2TH", "NT", "2 Thessalonians", "2 థెస్సలొనీకయులకు"),
    (54, "1TI", "NT", "1 Timothy",       "1 తిమోతికి"),
    (55, "2TI", "NT", "2 Timothy",       "2 తిమోతికి"),
    (56, "TIT", "NT", "Titus",           "తీతుకు"),
    (57, "PHM", "NT", "Philemon",        "ఫిలేమోనుకు"),
    (58, "HEB", "NT", "Hebrews",         "హెబ్రీయులకు"),
    (59, "JAS", "NT", "James",           "యాకోబు"),
    (60, "1PE", "NT", "1 Peter",         "1 పేతురు"),
    (61, "2PE", "NT", "2 Peter",         "2 పేతురు"),
    (62, "1JN", "NT", "1 John",          "1 యోహాను"),
    (63, "2JN", "NT", "2 John",          "2 యోహాను"),
    (64, "3JN", "NT", "3 John",          "3 యోహాను"),
    (65, "JUD", "NT", "Jude",            "యూదా"),
    (66, "REV", "NT", "Revelation",      "ప్రకటన గ్రంథము"),
]

# Alternate book codes occasionally found in BibleWorks VPL files
USFM_ALIASES = {
    "SOL": "SNG", "SOS": "SNG", "SON": "SNG",
    "EZE": "EZK", "JOE": "JOL", "NAH": "NAM",
    "PHI": "PHP", "JAM": "JAS", "JDE": "JUD",
    "MAR": "MRK", "JOH": "JHN", "PHL": "PHM",
    "1JO": "1JN", "2JO": "2JN", "3JO": "3JN",
}

# Curated daily verse references (book_id, chapter, verse)
DAILY_VERSE_REFS = [
    (1, 1, 1), (19, 23, 1), (19, 27, 1), (19, 46, 1), (19, 119, 105),
    (19, 121, 1), (20, 3, 5), (23, 40, 31), (23, 41, 10), (24, 29, 11),
    (40, 6, 33), (40, 11, 28), (40, 28, 20), (43, 3, 16), (43, 14, 6),
    (43, 15, 5), (45, 8, 28), (45, 12, 2), (46, 13, 4), (48, 5, 22),
    (49, 2, 8), (50, 4, 6), (50, 4, 13), (55, 1, 7), (58, 11, 1),
    (59, 1, 5), (60, 5, 7), (62, 4, 19), (66, 21, 4),
]

# ---------------------------------------------------------------------------
# Telugu Unicode -> Natural Phonetic Roman Telugu Transliterator
# ---------------------------------------------------------------------------
VOWELS = {
    "అ": "a",  "ఆ": "aa", "ఇ": "i",  "ఈ": "ee", "ఉ": "u",  "ఊ": "oo",
    "ఋ": "ru", "ౠ": "roo","ఌ": "lu", "ౡ": "loo",
    "ఎ": "e",  "ఏ": "e",  "ఐ": "ai", "ఒ": "o",  "ఓ": "o",  "ఔ": "au",
}

MATRAS = {
    "ా": "aa", "ి": "i",  "ీ": "ee", "ు": "u",  "ూ": "oo",
    "ృ": "ru", "ౄ": "roo","ె": "e",  "ే": "e",  "ై": "ai",
    "ొ": "o",  "ో": "o",  "ౌ": "au",
}

CONSONANTS = {
    "క": "k",  "ఖ": "kh", "గ": "g",  "ఘ": "gh", "ఙ": "ng",
    "చ": "ch", "ఛ": "chh","జ": "j",  "ఝ": "jh", "ఞ": "ny",
    "ట": "t",  "ఠ": "th", "డ": "d",  "ఢ": "dh", "ణ": "n",
    "త": "t",  "థ": "th", "ద": "d",  "ధ": "dh", "న": "n",
    "ప": "p",  "ఫ": "ph", "బ": "b",  "భ": "bh", "మ": "m",
    "య": "y",  "ర": "r",  "ఱ": "r",  "ల": "l",  "ళ": "l",
    "వ": "v",  "శ": "sh", "ష": "sh", "స": "s",  "హ": "h",
}

DIGITS = {
    "౦": "0", "౧": "1", "౨": "2", "౩": "3", "౪": "4",
    "౫": "5", "౬": "6", "౭": "7", "౮": "8", "౯": "9",
}

VIRAMA = "్"
ANUSVARA = "ం"
VISARGA = "ః"
CHANDRABINDU = "ఁ"

# Consonants before which anusvara (ం) sounds like 'n' rather than 'm'
NASAL_N_BEFORE = set("కఖగఘఙచఛజఝఞటఠడఢణతథదధనసశష")


def telugu_to_roman(text: str) -> str:
    """Convert Telugu Unicode text to natural, consistent Roman Telugu."""
    out = []
    n = len(text)
    i = 0
    while i < n:
        ch = text[i]

        if ch in CONSONANTS:
            base = CONSONANTS[ch]
            if i + 1 < n and text[i + 1] == VIRAMA:
                out.append(base)
                i += 2
            elif i + 1 < n and text[i + 1] in MATRAS:
                out.append(base + MATRAS[text[i + 1]])
                i += 2
            else:
                out.append(base + "a")
                i += 1
        elif ch in VOWELS:
            out.append(VOWELS[ch])
            i += 1
        elif ch == ANUSVARA:
            nxt = text[i + 1] if i + 1 < n else ""
            if nxt in NASAL_N_BEFORE:
                out.append("n")
            else:
                out.append("m")
            i += 1
        elif ch == VISARGA:
            out.append("h")
            i += 1
        elif ch == CHANDRABINDU:
            out.append("n")
            i += 1
        elif ch in DIGITS:
            out.append(DIGITS[ch])
            i += 1
        elif ch in ("\u200c", "\u200d"):  # ZWNJ / ZWJ
            i += 1
        else:
            out.append(ch)
            i += 1

    result = "".join(out)
    # Clean whitespace
    result = re.sub(r"[ \t]+", " ", result).strip()
    return result


def parse_vpl_lines(lines):
    """
    Parse eBible.org VPL lines.
    Typical format: 'GEN 1:1 ఆరంభంలో దేవుడు ఆకాశాలనూ భూమినీ సృష్టించాడు.'
    """
    code_to_id = {b[1]: b[0] for b in BOOKS_66}
    verses = []
    pattern = re.compile(r"^([1-3]?[A-Z]{2,3})\s+(\d+):(\d+)\s+(.*)$")
    for raw in lines:
        line = raw.strip()
        if not line:
            continue
        m = pattern.match(line)
        if not m:
            continue
        code, chap_s, verse_s, text = m.groups()
        code = USFM_ALIASES.get(code.upper(), code.upper())
        if code not in code_to_id:
            continue
        text = text.strip()
        if not text:
            continue
        verses.append((code_to_id[code], int(chap_s), int(verse_s), text))
    return verses


def create_database(db_path: Path, verses):
    if db_path.exists():
        db_path.unlink()
    db_path.parent.mkdir(parents=True, exist_ok=True)

    conn = sqlite3.connect(str(db_path))
    cur = conn.cursor()

    cur.executescript("""
        PRAGMA journal_mode = DELETE;
        PRAGMA synchronous = OFF;

        CREATE TABLE metadata (
            key TEXT PRIMARY KEY,
            value TEXT NOT NULL
        );

        CREATE TABLE books (
            id INTEGER PRIMARY KEY,
            code TEXT NOT NULL UNIQUE,
            testament TEXT NOT NULL,
            english_name TEXT NOT NULL,
            telugu_name TEXT NOT NULL,
            roman_name TEXT NOT NULL,
            chapter_count INTEGER NOT NULL DEFAULT 0
        );

        CREATE TABLE verses (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            book_id INTEGER NOT NULL,
            chapter INTEGER NOT NULL,
            verse INTEGER NOT NULL,
            telugu_text TEXT NOT NULL,
            roman_text TEXT NOT NULL,
            UNIQUE(book_id, chapter, verse),
            FOREIGN KEY(book_id) REFERENCES books(id)
        );

        CREATE INDEX idx_verses_book_chap ON verses(book_id, chapter, verse);

        CREATE VIRTUAL TABLE verses_fts USING fts5(
            telugu_text,
            roman_text,
            content='verses',
            content_rowid='id',
            tokenize='unicode61'
        );

        CREATE TABLE daily_verses (
            day_index INTEGER PRIMARY KEY,
            book_id INTEGER NOT NULL,
            chapter INTEGER NOT NULL,
            verse INTEGER NOT NULL
        );
    """)

    # Insert metadata
    meta = [
        ("app_name_te", "పరిశుద్ధ గ్రంథము"),
        ("app_name_en", "Parishuddha Grandham"),
        ("translation", "Indian Revised Version (IRV) - Telugu - 2019"),
        ("copyright", "Copyright © 2017, 2019 Bridge Connectivity Solutions Pvt. Ltd."),
        ("license", "CC BY-SA 4.0 (https://creativecommons.org/licenses/by-sa/4.0/)"),
        ("source", "https://ebible.org/find/details.php?id=tel2017"),
    ]
    cur.executemany("INSERT INTO metadata(key, value) VALUES (?, ?)", meta)

    # Calculate chapter counts per book from actual verses
    chap_counts = {}
    for b_id, chap, _, _ in verses:
        chap_counts[b_id] = max(chap_counts.get(b_id, 0), chap)

    book_rows = []
    for b_id, code, testament, en_name, te_name in BOOKS_66:
        roman_name = telugu_to_roman(te_name)
        book_rows.append((b_id, code, testament, en_name, te_name, roman_name, chap_counts.get(b_id, 0)))

    cur.executemany(
        "INSERT INTO books(id, code, testament, english_name, telugu_name, roman_name, chapter_count) VALUES (?, ?, ?, ?, ?, ?, ?)",
        book_rows,
    )

    verse_rows = []
    for b_id, chap, v_num, te_text in verses:
        roman_text = telugu_to_roman(te_text)
        verse_rows.append((b_id, chap, v_num, te_text, roman_text))

    cur.executemany(
        "INSERT OR REPLACE INTO verses(book_id, chapter, verse, telugu_text, roman_text) VALUES (?, ?, ?, ?, ?)",
        verse_rows,
    )

    # Populate FTS5 index
    cur.execute("INSERT INTO verses_fts(verses_fts) VALUES('rebuild');")

    # Populate daily verses (only those present in DB)
    existing_refs = {(r[0], r[1], r[2]) for r in verses}
    daily_rows = []
    idx = 0
    for ref in DAILY_VERSE_REFS:
        if ref in existing_refs:
            daily_rows.append((idx, ref[0], ref[1], ref[2]))
            idx += 1
    if not daily_rows and verses:
        for i, v in enumerate(verses[:10]):
            daily_rows.append((i, v[0], v[1], v[2]))
    cur.executemany(
        "INSERT INTO daily_verses(day_index, book_id, chapter, verse) VALUES (?, ?, ?, ?)",
        daily_rows,
    )

    conn.commit()
    cur.execute("VACUUM;")
    conn.close()


def self_test():
    """Verify transliteration accuracy and SQLite + FTS5 schema using verified IRV verses."""
    samples = [
        ("GEN 1:1 ఆరంభంలో దేవుడు ఆకాశాలనూ భూమినీ సృష్టించాడు.", "aarambhamlo devudu"),
        ("PSA 23:1 దావీదు కీర్తన. యెహోవా నా కాపరి. నాకు ఏ లోటూ లేదు.", "yehovaa naa kaapari"),
        ("MAT 6:33 అయితే మీరు మొట్ట మొదట దేవుని రాజ్యాన్నీ ఆయన నీతినీ వెదకండి.", "devuni raajyaannee"),
        ("JHN 3:16 దేవుడు లోకాన్ని ఎంతో ప్రేమించాడు.", "devudu lokaanni ento preminchaadu"),
        ("ROM 8:28 దేవుణ్ణి ప్రేమించేవారికి మేలు కలిగేలా దేవుడు అన్నిటినీ సమకూర్చి జరిగిస్తాడని మనకు తెలుసు.", "devunni preminchevaariki"),
    ]
    print("Title transliteration:", telugu_to_roman("పరిశుద్ధ గ్రంథము"))
    assert "parishuddha" in telugu_to_roman("పరిశుద్ధ గ్రంథము")
    assert "granthamu" in telugu_to_roman("పరిశుద్ధ గ్రంథము")

    parsed = parse_vpl_lines([s[0] for s in samples])
    assert len(parsed) == 5, f"Expected 5 parsed verses, got {len(parsed)}"
    for (_, _, _, te_text), (_, expected_frag) in zip(parsed, samples):
        rom = telugu_to_roman(te_text)
        print(f"  TE: {te_text}\n  RO: {rom}")
        assert expected_frag in rom.lower(), f"Expected '{expected_frag}' in '{rom}'"

    tmp_db = Path("/tmp/test_parishuddha_grandham.db")
    create_database(tmp_db, parsed)
    conn = sqlite3.connect(str(tmp_db))
    cur = conn.cursor()
    assert cur.execute("SELECT COUNT(*) FROM books").fetchone()[0] == 66
    assert cur.execute("SELECT COUNT(*) FROM verses").fetchone()[0] == 5
    # Verify FTS5 search works in both Telugu and Roman Telugu
    te_hits = cur.execute("SELECT COUNT(*) FROM verses_fts WHERE verses_fts MATCH 'దేవుడు'").fetchone()[0]
    ro_hits = cur.execute("SELECT COUNT(*) FROM verses_fts WHERE verses_fts MATCH 'devudu'").fetchone()[0]
    assert te_hits >= 3 and ro_hits >= 3, f"FTS5 hits unexpected: te={te_hits}, ro={ro_hits}"
    conn.close()
    tmp_db.unlink()
    print("SELF-TEST PASSED: Transliteration, 66-book schema, and Telugu/Roman FTS5 verified.")


def main():
    parser = argparse.ArgumentParser(description="Build offline Telugu Bible SQLite DB")
    parser.add_argument("--input", help="Optional local path to tel2017_vpl.zip")
    parser.add_argument("--output", default="assets/db/parishuddha_grandham.db", help="Output SQLite DB path")
    parser.add_argument("--self-test", action="store_true", help="Run built-in verification test")
    args = parser.parse_args()

    if args.self_test:
        self_test()
        return

    zip_path = Path(args.input) if args.input else Path("scripts/tel2017_vpl.zip")
    if not zip_path.exists():
        print(f"Downloading Telugu IRV (CC BY-SA 4.0) from {EBIBLE_VPL_URL} ...")
        zip_path.parent.mkdir(parents=True, exist_ok=True)
        req = urllib.request.Request(
            EBIBLE_VPL_URL,
            headers={"User-Agent": "Mozilla/5.0 (compatible; Google-Agent; +https://developers.google.com/crawling/docs/crawlers-fetchers/google-agent)"},
        )
        with urllib.request.urlopen(req, timeout=60) as resp, open(zip_path, "wb") as out_f:
            out_f.write(resp.read())
        print(f"Downloaded to {zip_path}")

    vpl_lines = []
    with zipfile.ZipFile(zip_path, "r") as zf:
        txt_files = [n for n in zf.namelist() if n.lower().endswith(".txt") and "vpl" in n.lower()]
        if not txt_files:
            txt_files = [n for n in zf.namelist() if n.lower().endswith(".txt")]
        if not txt_files:
            sys.exit("Error: No VPL .txt file found inside zip archive.")
        target = txt_files[0]
        print(f"Parsing {target} ...")
        with zf.open(target) as f:
            vpl_lines = [line.decode("utf-8-sig", errors="replace") for line in f]

    verses = parse_vpl_lines(vpl_lines)
    if len(verses) < 30000:
        print(f"Warning: parsed {len(verses)} verses (expected ~31,102 for full 66-book Bible).")

    out_path = Path(args.output)
    create_database(out_path, verses)

    books_present = len({v[0] for v in verses})
    chapters_present = len({(v[0], v[1]) for v in verses})
    print(f"Success! Built {out_path}")
    print(f"  Books:    {books_present} / 66")
    print(f"  Chapters: {chapters_present}")
    print(f"  Verses:   {len(verses)}")


if __name__ == "__main__":
    main()
