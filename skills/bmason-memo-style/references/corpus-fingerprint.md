# Corpus fingerprint: quantitative targets

Corpus: seven memos, 33,523 alphabetic tokens, 1,369 sentences (pdftotext extraction; see
`/workspace/tmp/style/corpus_stats.md` for the full run and `/workspace/myWriting/txt/*.txt`
for source). GBT_Memo_282 (GBT 282), NGVLA_43, NGVLA_67, gbt_memo251 (GBT 251), imfiterrs,
naasc-memo-113 (NAASC 113), ngvlatp.

**Token count, corrected:** this file previously reported 34,593 words. Running this file's
own normalization code (rejoin hyphenated line breaks, collapse whitespace, then
`re.findall(r"[A-Za-z']+", text)` over the concatenated corpus — see the snippet under
"Reproducing these numbers" below) gives **33,523** alphabetic tokens, not 34,593. All
per-1000 rates below use 33,523 as the denominator.

**Correction to `corpus_stats.md`:** its i.e./e.g. table used an unescaped regex (`i.e`
and `e.g` as "any char" patterns, so it matched inside ordinary words like "site" and
"edge") and over-counted by roughly 20x. The true literal counts, `grep -o "i\.e\."` /
`grep -o "e\.g\."` per file, are below. Every other table in `corpus_stats.md`, including
sentence-length, pronouns, and the AI-slop table, was checked against literal `grep -o`
counts on the de-hyphenated corpus and reproduces within rounding — treat those as reliable,
subject to the sentence-splitter caveat below.

## Sentence length

| Document | Mean | Median | 10th %ile | 90th %ile | Frac >40w | Frac <10w |
|---|---|---|---|---|---|---|
| GBT 282 | 23.7 | 20.5 | 3 | 41 | 11.7% | 21.7% |
| NGVLA 43 | 27.4 | 21.5 | 6 | 58 | 17.5% | 13.5% |
| NGVLA 67 | 29.3 | 24.0 | 12 | 52 | 17.3% | 5.3% |
| GBT 251 | 20.0 | 18 | 3 | 40 | 8.9% | 30.2% |
| imfiterrs | 41.3 | 28 | 11 | 92 | 36.5% | 6.3% |
| NAASC 113 | 31.4 | 25.0 | 6 | 69 | 22.0% | 16.1% |
| ngvlatp | 24.9 | 21 | 2 | 48 | 20.5% | 25.6% |
| **Corpus** | **25.3** | **21** | **4** | **48** | **14.8%** | **19.8%** |

**Caveat:** this table comes from a naive period/question-mark/exclamation splitter run
directly on pdftotext output, with no reproducible script checked in alongside it and no
filtering of non-prose material. pdftotext splits some display equations and their
"where..." glosses into short sentence-fragments (a stray "(1)" or a lone symbol clause
reads as a one-word "sentence" to a naive splitter), which inflates the <10-word tail,
especially in the equation-dense docs (imfiterrs, NAASC 113, NGVLA 67). The same splitter
also chops each memo's bibliography into one "sentence" per reference line, which pads the
short-sentence tail further and has nothing to do with prose rhythm. Treat the <10-word
fraction as an **upper bound** on genuinely short declarative sentences, not a target to
hit exactly, and treat the whole table as indicative rather than exact. What the spread
does support is that sentence length varies **widely** within a memo — short and long
sentences both occur in every page-length stretch — not that it is deliberately
"bimodal": with a splitter this noisy, and without separating equation/bibliography
fragments from prose, the data cannot distinguish a true two-peaked distribution from a
single wide one. Describe the corpus as wide-spread, not bimodal.

## Pronoun rates (per 1000 words)

| Document | "I" | "we" | "our" | "one" | "you" |
|---|---|---|---|---|---|
| GBT 282 | 2.11 | 1.40 | 2.81 | 1.40 | 0.00 |
| NGVLA 43 | 0.18 | 7.84 | 0.36 | 0.73 | 0.18 |
| NGVLA 67 | 5.04 | 0.36 | 0.72 | 1.44 | 0.12 |
| GBT 251 | 0.17 | 3.06 | 0.83 | 2.65 | 0.50 |
| imfiterrs | 2.30 | 0.38 | 0.00 | 1.15 | 0.38 |
| NAASC 113 | 0.00 | 9.18 | 1.08 | 1.08 | 0.00 |
| ngvlatp | 0.00 | 6.19 | 0.00 | 0.00 | 0.00 |
| **Corpus** | **1.56** | **3.64** | **0.75** | **1.65** | **0.26** |

The I/we split tracks authorship, not a style rule: single-author memos (NGVLA 67,
GBT 282, imfiterrs) run "I"-heavy; co-authored ones (NGVLA 43, NAASC 113, ngvlatp) run
"we"-heavy with "I" near zero. GBT 251 is single-author but institutional in register
("we" 3.06) with "I" reserved for two accountable moments (an erratum, a scope admission)
— see `structure-and-genres.md` and `exemplars.md` for the actual sentences. **Rule for a
draft:** pick the ratio from the memo's real authorship, don't average the corpus rates.

## Punctuation rates (per 1000 words)

| Document | Em-dash | Semicolon |
|---|---|---|
| GBT 282 | 0.00 | 4.21 |
| NGVLA 43 | 2.55 | 2.19 |
| NGVLA 67 | 1.80 | 5.88 |
| GBT 251 | 1.90 | 5.71 |
| imfiterrs | 0.38 | 11.14 |
| NAASC 113 | 3.24 | 2.16 |
| ngvlatp | 1.03 | 5.15 |
| **Corpus** | **1.91** | **5.15** |

(Corpus totals, recomputed on 33,523 tokens: `grep -o "—" *.txt | wc -l` → 66 em-dashes,
`grep -o ";" *.txt | wc -l` → 178 semicolons — 1.97/1k and 5.31/1k respectively.)
Colons run `grep -o ":" *.txt | wc -l` → **240** (~7.2/1k corpus-wide; the file previously
said 223, ~6.4/1k — 240 is what the command actually returns, spot-checked against context
and all legitimate prose colons, not citation/URL artifacts). Open-parens run
`grep -o "(" *.txt | wc -l` → **791** (~23.6/1k corpus-wide, not 660/~19/1k as previously
stated), heaviest in GBT 251 and NGVLA 67. GBT 282 alone uses zero em-dashes — the device
is common but not universal; don't force one into every paragraph of a short derivation
note.

**Em-dash asides vs. raw dash count:** the 66 figure is em-dash *characters*, not
parenthetical asides — a dash used to bracket an aside (`...text—aside—more text...`)
takes two characters per aside, and some em-dashes are used singly (a trailing "—and so
on" continuation, not a bracketed aside). Splitting the corpus into naive sentences and
counting how many contain two or more em-dashes (`sum(1 for s in sentences if
s.count("—")>=2)`, sentences from `re.split(r'(?<=[.!?])\s+', text)` on the normalized
text) finds **24 sentences with a paired em-dash aside** — call it roughly a third to a
half of the 66 raw dash characters, i.e. **~0.7 asides per 1000 words** (24/33,523). The
other ~17 em-dashes are single, non-paired uses. Target a draft at roughly this rate — of
the order of one paired aside every page or two — not one per paragraph.

## Hedge and discourse-marker rates (corrected literal counts, corpus-wide)

Counts unchanged from the original run (each reproducible via the `grep -o`/`grep -io`
commands under "Reproducing these numbers" below); per-1k values recomputed on the
corrected 33,523-token denominator.

| Marker | Count | per 1k words |
|---|---|---|
| i.e. | 21 | 0.63 |
| e.g. | 40 | 1.19 |
| "roughly" | 11 | 0.33 |
| "of order" | 4 | 0.12 |
| "in practice" | 4 | 0.12 |
| "Note that" | 13 | 0.39 |
| "modest" (incl. "modestly") | 11 | 0.33 |
| "somewhat" | 10 | 0.30 |
| "significant" (incl. "significantly") | 23 | 0.69 |
| "reasonable"/"reasonably" | 14 | 0.42 |
| "clearly" | 7 | 0.21 |
| "presumably" | 2 | 0.06 |
| "conservative" | 5 | 0.15 |
| "rule of thumb" | 1 | 0.03 |
| "Overall" (paragraph-opener, not a wrap-up) | 9 | 0.27 |

## AI-slop / filler check (all zero or literal, corpus-wide)

| Word/phrase | Count | Note |
|---|---|---|
| "utilize" | 0 | always "use" |
| "In summary" | 0 | — |
| "unfortunately" | 0 | caveats stated flat, no editorializing |
| "should be noted" | 0 | "Note that"/"Note:" instead |
| "comprehensive" | 1 | literal ("a slightly less comprehensive version of the C97 equations"), not self-praise |
| "leverage" | 0 as jargon | one literal-mechanical use ("this is leveraged...into a high point source survey speed", GBT 251) |
| "delve" / "holistic" / "paradigm" / "seamless" / "robust framework" | 0 | — |
| "It should be noted that" / "It is worth mentioning" | 0 | — |

## Sentence-initial word distribution (top of corpus list, 1,369 sentences)

"The" (232), "This" (91), "For" (56), "We" (42), "In" (39), "These" (32), "It" (28), "As"
(24), "A" (22), "Figure" (19/20), "I" (16), "If" (21), "Note" (11), "There" (10), "When"
(10), "However" (8). "Thus" opens zero sentences in the corpus. A draft that never opens a
sentence with "This," "For," or a bare "Note" is under-imitating; a draft that opens every
third sentence with "However" or "Furthermore" is over-imitating a marker this corpus barely
uses (1 "furthermore," 0 "moreover" beyond a single hit).

## Targets for a draft (per 1000 words, unless noted)

- Sentence length: median 18-24 words; wide spread around that median (10th-90th percentile
  roughly 4-55 on the raw, uncleaned splitter — see the caveat above), some sentences under
  10 words and some over 40 in every page-length stretch — a uniformly medium sentence
  rhythm is wrong even if each sentence is clean. Don't read this as bimodal; it's a wide
  single distribution measured with a noisy tool.
- Roughly 2 em-dash characters per 1000 words, of which perhaps 1 in 3 pairs up into an
  aside (~0.7 paired asides per 1000 words, see above) — most em-dashes in this corpus are
  single, not bracketing pairs. Semicolons ~5/1000. Open-parens ~24/1000 (791 total on
  33,523 tokens) — of the order observed, not a quota.
- e.g./i.e. combined: of the order of 1-2 per 1000 words; prefer "e.g." roughly 2x as often
  as "i.e." (40 vs 21 corpus-wide).
- "we"/"I" combined: of the order of 3-5 per 1000 words, split by actual authorship (see
  pronoun table); "I" only where the author is personally accountable if the piece is
  otherwise "we."
- Hedge words: aim for the rates actually observed (per 1000 words, from the table above —
  roughly: "significant" 0.7, "reasonable" 0.4, "Note that" 0.4, "roughly"/"modest" 0.3
  each, "somewhat" 0.3, "clearly" 0.2, "conservative" 0.15, "of order"/"in practice" 0.1
  each, "presumably"/"rule of thumb" ≤0.1). Most of these sit below 0.7 per 1000 words —
  that's of the order to write to, not a 1-3-per-1000 quota, and there's no evidence a
  draft must always include every marker; never stack more than one in a single sentence.
- Zero: utilize, comprehensive (except literally), leverage (except literally), delve,
  holistic, paradigm, seamless, "In summary," "It should be noted," "unfortunately."
- "Note that"/"Note:" as a bare flag immediately followed by substance: 13 in the whole
  corpus, i.e. about 0.4 per 1000 words or one every four to five pages; a few per memo,
  not one per page.

## Reproducing these numbers

```bash
cd /workspace/myWriting/txt
# literal i.e./e.g. (escape the dots!)
grep -o "i\.e\." *.txt | wc -l          # 21
grep -o "e\.g\." *.txt | wc -l          # 40
grep -o "—" *.txt | wc -l               # 66 em-dashes
grep -o ";" *.txt | wc -l               # 178 semicolons
grep -o ":" *.txt | wc -l               # 240 colons (corrects the earlier 223)
grep -o "(" *.txt | wc -l               # 791 opening parens (corrects the earlier 660)
grep -io "reasonabl[a-z]*" *.txt | wc -l  # 14
```

```python
# word count, pronoun rate, sentence split — de-hyphenate line breaks first
import re, glob
def normalize(t):
    t = re.sub(r'-\n\s*', '', t)          # rejoin hyphenated line breaks
    return re.sub(r'\s+', ' ', t.replace('\n', ' '))
text = " ".join(normalize(open(f, errors='replace').read())
                for f in glob.glob('*.txt'))
words = re.findall(r"[A-Za-z']+", text)
print(len(words), text.lower().count(" we "), text.lower().count(" i "))
# run on 9 Sep 2026: 33523 126 70 — 33,523 is the corrected token count used throughout
# this file (was misreported as 34,593).
```

```python
# paired em-dash asides: sentences containing 2+ em-dashes
import re, glob
def normalize(t):
    t = re.sub(r'-\n\s*', '', t)
    return re.sub(r'\s+', ' ', t.replace('\n', ' '))
text = " ".join(normalize(open(f, errors='replace').read()) for f in glob.glob('*.txt'))
sents = re.split(r'(?<=[.!?])\s+', text)
print(sum(1 for s in sents if s.count('—') >= 2))   # 24
```

The de-hyphenation step matters: pdftotext breaks words like "Base-\nline" across lines,
and a naive `\n`-strip without removing the trailing space leaves "Base line" instead of
"Baseline," which silently fails substring/quote matches and skews word counts.

## Provenance: these are not seven independent samples of one author's style

Per-document rates above (and any per-document comparison drawn from them) should not be
read as seven independent measurements of "Mason's style," because authorship and
drafting are mixed within the corpus:

- **NGVLA 43** and **NAASC 113** are co-authored memos, not solo Mason prose — see the
  pronoun table above, where both run "we"-heavy with "I" near zero, consistent with
  shared drafting rather than a stylistic choice.
- **GBT 251**'s acknowledgements state that much of its §3 is based on an early draft by
  Goran Sandell (`/workspace/myWriting/txt/gbt_memo251.txt:960-961`: "Acknowledgements:
  Much of the material in § 3 is based on an early draft science case for GBT Bolometer
  Arrays written by Goran Sandell."). Its "Consider..." worked examples, cited in
  `exemplars.md`, come from that assembled memo's register, not demonstrably from Mason's
  own first-draft sentences.

Treat corpus-wide and per-document numbers as a fingerprint of the assembled written
record available for this exercise, not as seven independent draws from one author's
underlying distribution; repeated derivations that reappear across memos (e.g. the LAS
convention survey, adopted in more than one memo) are likewise not independent
observations and shouldn't be double-counted as separate confirmations of a habit.
