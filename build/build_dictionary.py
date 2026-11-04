"""Builds Dictionary.lua for Felocution's autocorrect.

    python build_dictionary.py

Sources, all baked into the addon so nothing is fetched in game:
  - wordfreq: the 30,000 most common English words, ranked by frequency
  - Wikipedia's machine-readable list of common misspellings (~4,300)
  - Hunspell en_US (en_US.aff/.dic here) to tell rare real words from typos
  - wow_terms.txt and chat_terms.txt beside this script: game and chat words
    that must never be "corrected"
"""
import re, urllib.request
from pathlib import Path
from wordfreq import top_n_list
from spylls.hunspell import Dictionary as Hunspell

HERE = Path(__file__).resolve().parent
OUT = HERE.parent / "Dictionary.lua"
SIZE = 30000      # common words: accepted, and offered as corrections
RARE = 70000      # rarer words: accepted as typed unless one slip from a common word

def lines(name):
    return [w.strip().lower() for w in (HERE / name).read_text(encoding="utf-8").split()
            if w.strip() and not w.startswith("#")]

# --- misspellings -----------------------------------------------------------
url = ("https://en.wikipedia.org/w/index.php?title="
       "Wikipedia:Lists_of_common_misspellings/For_machines&action=raw")
raw = urllib.request.urlopen(urllib.request.Request(url, headers={"User-Agent": "felocution-build/1.0"}),
                             timeout=60).read().decode("utf-8")
fixes = {}
for bad, good in re.findall(r"^\s*([a-zA-Z']+)->\s*([^\n<]+?)\s*$", raw, re.M):
    bad = bad.lower()
    good = good.split(",")[0].strip()          # "a, b" means ambiguous: take the first
    if re.fullmatch(r"[A-Za-z' ]+", good) and bad != good.lower():
        fixes[bad] = good

# Chat-speak misspellings and missing apostrophes, which wordfreq counts as
# words because people type them so often.
fixes.update({
    "teh": "the", "hte": "the", "taht": "that", "thta": "that", "adn": "and", "nad": "and",
    "yuo": "you", "yoru": "your", "waht": "what", "wnat": "want", "jsut": "just", "knwo": "know",
    "dont": "don't", "cant": "can't", "didnt": "didn't", "doesnt": "doesn't", "isnt": "isn't",
    "wasnt": "wasn't", "werent": "weren't", "arent": "aren't", "wouldnt": "wouldn't",
    "couldnt": "couldn't", "shouldnt": "shouldn't", "havent": "haven't", "hasnt": "hasn't",
    "hadnt": "hadn't", "wont": "won't", "im": "I'm", "ive": "I've", "youre": "you're",
    "youve": "you've", "youll": "you'll", "theyre": "they're", "theyve": "they've",
    "thats": "that's", "whats": "what's", "theres": "there's", "heres": "here's",
    "wheres": "where's", "whos": "who's", "weve": "we've", "itll": "it'll", "lets": "let's",
    "shouldve": "should've", "wouldve": "would've", "couldve": "could've", "ill": "I'll",
    "id": "I'd", "alot": "a lot", "becuz": "because", "wierd": "weird", "recieve": "receive",
    "definately": "definitely", "defenitly": "definitely", "seperate": "separate",
    # short chat typos, too short to guess safely
    "helo": "hello", "hye": "hey", "hey": "hey", "ned": "need", "nedd": "need", "kil": "kill",
    "redy": "ready", "raedy": "ready", "bga": "bag", "gorup": "group", "grup": "group",
    "jion": "join", "joni": "join", "hlep": "help", "hepl": "help", "tnak": "tank", "thnx": "thanks",
    "pls": "pls", "sory": "sorry", "srry": "sorry", "whn": "when", "wehn": "when", "wat": "what",
    "nto": "not", "hwo": "how", "woh": "who", "fo": "of", "ot": "to", "si": "is", "ti": "it",
    "nad": "and", "yse": "yes", "yea": "yea", "gona": "gonna", "wana": "wanna", "kno": "know",
    "agian": "again", "becasue": "because", "becuase": "because",
})
# Real words the misspelling list would rewrite. (ill, id, lets and wont stay
# fixed on purpose: in chat they are nearly always I'll, I'd, let's, won't.)
for real in ("its", "were", "hell", "shell", "well", "wed", "shed", "hed", "cause"):
    fixes.pop(real, None)

# Bad entries found by testing. Some turn a typo into the wrong word, and a few
# into something you would not want to say by accident.
for bad in ("gya", "gae", "afair", "toke", "mear", "lukid", "ihaca", "cmo", "cxan", "lavae",
            "dyas", "chasr", "fiel", "tast", "wass", "noth", "ot", "strat", "thru", "altho"):
    fixes.pop(bad, None)
fixes.update({
    "firts": "first", "cpoy": "copy", "boaut": "about", "eles": "else", "sinse": "since",
    "snese": "sense", "leanr": "learn", "tyhe": "the", "turnk": "trunk", "tonite": "tonight",
    "doens": "doesn't", "sotyr": "story", "soudl": "should",
})

# --- words ------------------------------------------------------------------
speller = Hunspell.from_files(str(HERE / "en_US"))   # LibreOffice's en_US, from wooorm/dictionaries
keep = set(lines("wow_terms.txt")) | set(lines("chat_terms.txt"))
for term in keep:
    fixes.pop(term, None)              # a protected word is never "fixed" (ot, strat, thru)
words, rare = [], []
seen = set()
for w in top_n_list("en", 200000):
    if not re.fullmatch(r"[a-z']+", w) or w in seen:
        continue
    if w in fixes and w not in keep:
        continue                       # a known misspelling is not a word
    seen.add(w)
    if len(words) < SIZE:
        words.append(w)
    elif w in keep or speller.lookup(w):
        # Past the common words the web's own typos creep in (awsome,
        # somone, preety); only a properly spelled word is trusted as rare.
        rare.append(w)
    if len(rare) >= RARE:
        break
extra = sorted(keep)                    # all of them, so Correct.lua can rank them as common

def lua_str(s):
    return s.replace("\\", "\\\\").replace('"', '\\"')

out = ["-- Generated by build/build_dictionary.py. Do not edit by hand; edit the",
       "-- build script or its word lists and run it again.",
       "local _, F = ...",
       "-- Most common first: the rank is how a correction chooses between two",
       "-- equally close words.",
       "F.DICT = [[" + " ".join(words) + "]]",
       "-- Rarer words (and the web's commonest typos, which is why they are not",
       "-- trusted outright): kept as typed unless one slip from a common word.",
       "F.DICT_RARE = [[" + " ".join(rare) + "]]",
       "-- Game and chat words: never corrected, and offered as corrections.",
       "F.DICT_EXTRA = [[" + " ".join(extra) + "]]",
       "-- Common misspellings, fixed outright.",
       "F.FIXES = {"]
for bad in sorted(fixes):
    out.append('  ["%s"] = "%s",' % (lua_str(bad), lua_str(fixes[bad])))
out.append("}")
OUT.write_text("\n".join(out) + "\n", encoding="utf-8", newline="\n")
print(f"{len(words)} words, {len(rare)} rare, {len(extra)} game/chat terms, {len(fixes)} fixes -> {OUT} "
      f"({OUT.stat().st_size // 1024} KB)")
