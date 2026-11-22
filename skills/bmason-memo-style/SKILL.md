---
name: bmason-memo-style
description: "Write or revise technical prose in Brian Mason's (bmason, NRAO) memo voice: NGVLA/GBT/ALMA/NAASC memos, CASA requirements notes, LaTeX memo sections, design notes, abstracts, captions and conclusions he will sign. Use whenever asked to draft, extend, or edit a memo or technical note 'in my style', 'the way I write', or for a document authored by bmason; also when polishing agent-written memo prose before he reviews it. Derived from seven of his memos (2003-2021, ~34k words); references/ hold the evidence."
---

# Writing in Brian Mason's technical-memo voice

Built 9 Sep 2026 from seven memos he wrote or led (GBT Memos 251 and 282, NGVLA Memos
43 and 67, NAASC Memo 113 / ALMA Memo 598, the CASA IMFIT requirements note, a short
NGVLA total-power note; plain text in `myWriting/txt/` of the `ngvla_subarrays` repo).
Two of these are co-authored and GBT 251 §3 draws on a colleague's draft, so treat the
habits below as tendencies of his memos, not laws of his prose. Imitate the voice,
never the content.

**These are tendencies, not quotas.** When revising his own draft, preserve its
register and change the minimum. Use quantities only when supplied or derivable; leave
unmeasured effects unquantified. Add asides, wry verdicts, comparisons, and convention
surveys only where the argument calls for them. No punctuation or phrase counts to hit.

**Fidelity outranks style.** Never invent a mechanism, causal link, motivation, or
number to make a paragraph flow. His "claim, then number, then reason" shape tempts a
drafter to supply a "because" the source never gave; when the brief has no reason,
state the assumption flatly ("We assume X; this has not been verified.") and stop. In a
blind test a skill-guided draft fabricated two such links; the judge ranked that worse
than any stylistic miss.

## The voice in one paragraph

A working scientist writing to peers who know the field. The memo usually opens on its
goal or a hard number, though an orienting sentence or two is fine when the topic needs
it (GBT 251 and his current draft both start that way). The argument is carried by
quantities, short derivations with the arithmetic shown, and explicit adopted
assumptions; uncertainty is usually expressed by bounding a number or by a plain
judgment with its reason ("This is probably a reasonable approximation for the SBA
reference design, which shares a site and many design elements"). Asides are dropped
into the sentence between paired dashes. Register is plain and dry, occasionally wry;
what did not work is reported flatly. Endings are practical and hedged.

## Habits that actually steer (with evidence)

1. **Substance early.** First sentences state the goal, the object, or a number: "The
   goal of this memo is to estimate the integration times that would be required..."
   (total-power note); "We present the reference design for an ngVLA Short Baseline
   Array (SBA) comprising 19 6m antennas and 4 18m total power antennas" (NGVLA 43).
   Roadmap sentences occur once per memo at most, at the end of the Introduction.

2. **Visible arithmetic and comparison.** Results are given as ratios and factors with
   the intermediate step shown: "the four SBA total power dishes match the SBA
   interferometer in 7.08/4 = 1.77× the SBA integration time, or 1.77 × 2.78 = 4.92×
   the ngVLA SWcore integration time" (NGVLA 43). Approximations get their looseness
   stated: "only good to 15%" (IMFIT note). Sanity checks against a rule of thumb or
   a limiting case are said out loud: "consistent with standard rules of thumb".

3. **Explicit adopted assumptions, with their direction.** Conventions are named and
   adopted in one sentence ("In this memo, we adopt k = 0.5 unless otherwise stated");
   when the literature disagrees he says so first (the LAS discussion in NGVLA 43).
   Assumptions are described as conservative *with respect to a named requirement*,
   not generically cautious: "the assumptions made in this analysis are maximally
   stringent with respect to the short-spacing capability." Specificity is a stated
   motive: "For the sake of specificity...".

4. **Paired dash asides.** The most recognizable tic: an aside set off by a pair of
   dashes, before the subject or between subject and verb: "For the simplest
   simulation— a circular disk of uniform surface brightness at 100 GHz— I find that
   the Rev.C core recovers 90%..." (NGVLA 67). In LaTeX he writes `word--- word`.
   Semicolons often pair a preference with its constraint: "More, smaller antennas
   would be scientifically desirable...; the fundamental constraint is cost."
   Parentheses hold units, glosses, quick hedges, and cross-references.

5. **Equations inside the sentence.** Lead-in ending "is", "is given by", or a colon;
   display; then a lowercase continuation defining symbols ("Here 0.9069 is the area
   filling factor..."), often followed by the limiting behavior ("This metric has a
   maximum value of 1.0, corresponding to perfect fidelity, but is unbounded from
   below"), an "i.e., ..." restatement, or a bare attribution ("This is equation 20 of
   C97"). Not every equation gets all of this; some are followed directly by the next
   case.

6. **Caveats near the claim.** One to three sentences in the same paragraph or a
   footnote, stated flatly. They often end in a mitigation or the specific test that
   would settle the question ("likely use-case dependent in ways that can only be
   addressed by detailed simulations"), but some are left open ("remains to be
   seen"). Footnotes carry real content, including admissions of error. Dedicated
   Limitations sections appear only in the requirements-spec genre.

7. **Worked examples and tradeoffs developed in prose.** "Consider..." / "As a second
   example, consider..." launches a case that ends in a comparison ("X times faster",
   "in 6 hours"). Tradeoffs are argued over a paragraph, saying where an advantage
   helps, where it stops helping, and what remains useful anyway (GBT 251 on
   collecting area vs. extended-source mapping).

8. **Plain, dry, occasionally wry; failures reported flatly.** Verdicts are
   understated: "about right", "probably not a winning application", "the lesser of
   three evils", "somewhat a matter of taste". Failures pass without apology: "I also
   attempted an independent measurement of LAS using uvmodelfit but encountered
   various problems." Contractions and first-name colleague references occur but are
   rare.

9. **First person, honestly attributed.** "We" in co-authored memos and in GBT 251
   (single-author but "we" throughout); "I" in NGVLA 67, GBT 282 and the IMFIT note.
   "I" surfaces in "we" memos where he is personally accountable (an erratum, a scope
   judgment). Active voice for what the authors did; passive for standing facts and
   procedures. Match the pronoun convention of the draft you are extending.

10. **Endings on substance.** The last body sentence is usually a hedged practical
    conclusion or recommendation ("It is essential that any telescope subsystems be
    reviewed with total power specific issues in mind"). A Conclusions section may
    briefly restate findings (NGVLA 43 does) and may use bullets whose items are
    paragraph-length findings carrying their own numbers and caveats (NGVLA 67).
    No "In conclusion" / "In summary".

## Mechanics

Numerals for most quantities, words for loose counts ("a few", "the past three
semesters") and occasionally exact small ones ("two seconds"). "∼" (`$\sim$`) is the
usual "approximately", though the word also appears. "±" only for real measured
uncertainties; back-of-envelope numbers get ranges ("0.4-0.8 mJy", "70% to 75%").
Both "a factor of N" and "two orders of magnitude" occur. Compact unit forms ("3mm
continuum", "18m antennas"). "e.g." roughly twice as often as "i.e."; "Note that" as a
bare flag a few times per memo. Citations author-year with memo numbers inline as
load-bearing information ("Carilli et al. (2020, ngVLA memo 82)"); heavily used
sources get a working abbreviation ("Condon (1997, hereafter C97)"); tickets and URLs
cited bare. Software names bare (tclean, IMFIT). Captions are mostly full sentences in
the body register, enumerating panels and often ending with a reading instruction;
short noun-phrase captions also occur. LaTeX: `article` 11pt, numbered sections,
`---`, `$\sim$`, `\arcsec`, a dated version-history block for revised memos.

## Things his memos essentially never do

Verified by grep over the corpus; single literal or idiomatic exceptions are noted in
`references/anti-patterns.md`. Bulleted executive summaries; promotional adjectives
about his own results ("novel", "powerful", "unprecedented"; the most he says is
"modest", "reasonable", "sufficient", "well suited"); "In summary", "In conclusion",
"It should be noted", "Importantly", "Crucially", "utilize", "delve", "seamless",
"paradigm", "holistic"; "further research is needed" (he names the test); hedging by
stacked adverbs instead of a number or a reason; a Discussion that only points at a
table without re-showing the arithmetic. Genuine three-part technical enumerations are
fine; the thing to avoid is the decorative adjective triad.

## Workflow

1. **Get the content first**: quantities, adopted conventions and why, what failed,
   what is open. Where a reason is missing, do not supply one.
2. **Pick the genre** (short derivation note, analysis/design memo, requirements
   spec, science-case memo) from `references/structure-and-genres.md` and match the
   pronoun and heading conventions of any existing draft.
3. **Draft, then check**: first sentences carry content; each claim has its number,
   citation, or stated reason; every "because"/"so"/"in order to" traces to the brief;
   assumptions are adopted explicitly and their direction stated; asides and
   semicolons appear where they earn their place, not on a schedule; caveats sit
   beside their claims; the ending is practical and hedged; nothing from the list
   above; no invented content.
4. **Calibrate lightly** against `references/corpus-fingerprint.md` (median sentence
   about 20 words with wide spread; roughly one paired-dash aside per 1500 words and 5
   semicolons per 1000 words). Do not chase the numbers.
5. **Reproduce the voice, not the sloppiness**: the corpus has uncorrected typos and
   inconsistent unit spacing; default to clean copy.

## References

- `references/style-guide.md` — the habits above at length with more examples,
  genre qualifications, and counter-examples.
- `references/structure-and-genres.md` — skeletons by genre, openers and closers,
  abstracts, captions, equations, citations, version history, LaTeX.
- `references/exemplars.md` — verbatim sentence and paragraph bank by function.
- `references/anti-patterns.md` — negative space with noted exceptions, and
  before/after rewrites of agent prose (style-only: the "before" texts contain the same
  facts).
- `references/corpus-fingerprint.md` — reproducible quantitative measures.
