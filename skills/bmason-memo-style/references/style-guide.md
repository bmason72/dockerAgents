# Style guide (full length)

This expands the ten habits in `SKILL.md` with genre qualifications and the
counter-examples the corpus itself supplies. It does not restate SKILL.md's paragraphs —
read that file first; this file's job is the extra evidence, including the cases where a
habit does not hold. Sources: GBT 251 (`gbt_memo251.txt`), GBT 282 (`GBT_Memo_282.txt`),
NGVLA 43 (`NGVLA_43.txt`), NGVLA 67 (`NGVLA_67.txt`), NAASC 113/ALMA 598
(`naasc-memo-113.txt`), the CASA IMFIT requirements note (`imfiterrs.txt`), and the short
NGVLA total-power note (`ngvlatp.txt`). Arcsecond marks are mangled by pdftotext (`1700
.3` for 17″.3); quotes are corrected to normal double-prime. Every counter-example below
was checked against the source with `grep`.

## Provenance

Two source memos are co-authored (NGVLA 43, NAASC 113/ALMA 598): their "we"-voiced
sections reflect a collaboration, not necessarily one person's sentence-level habits.
GBT 251's Acknowledgements say "Much of the material in §3 is based on an early draft
science case ... written by Goran Sandell" (`gbt_memo251.txt:960-961`) — so §3's worked
examples demonstrate the finished memo's register more than individual drafting. Some
arithmetic patterns (the SBA/total-power time-ratio, the LAS discussion) recur across
memos on the same topic; treat repeated derivations as one observation, not several. None
of this invalidates the habits below — but weight clearly single-author passages (NGVLA
67, GBT 282, imfiterrs, most of GBT 251 outside §3) more heavily when a rule hinges on
one quote.

## 1. Substance early

Close to exceptionless for opening sentences — abstract, introduction, section opener
alike — but not a rule against ever setting a scene.

- "The goal of this memo is to estimate the integration times that would be
  required..." (ngvlatp.txt) "The CASA task IMFIT fits elliptical Gaussians to image
  data." (imfiterrs.txt)

**Roadmap sentences are usually one per memo, but not always.** GBT 251's Introduction
runs a full multi-sentence roadmap: "We begin with a general consideration...Next we look
in detail at several areas...Finally we summarize our conclusions..."
(`gbt_memo251.txt:65-73`). It appears once, at the end of the Introduction, and is not
repeated at each section head — the placement, not the one-sentence limit, is what's
worth imitating.

Genre: a design memo opens on a hardware spec, a derivation note on a stated goal, a
results memo on a finding; an orienting sentence or two before the substance is fine when
the topic needs it.

Counter-example (illustrative): "In this memo, we present a comprehensive overview of the
resolution and sensitivity tradeoffs..." — no number, no object, no goal.

## 2. Visible arithmetic and comparison

A strong tendency, not a per-sentence requirement — connective sentences often carry no
number at all.

- "the SBA interferometer matches the sensitivity of the ngVLA SWcore configuration in
  2.78× the integration time; the four SBA total power dishes match the SBA interferometer
  in 7.08/4 = 1.77× the SBA integration time..." (NGVLA_43.txt, §7) — the multiplication
  is spelled out, not left for the reader.
- "although the last approximation in this line is only good to 15%." (imfiterrs.txt)

**Comparisons take whatever form is clearest.** "Two orders of magnitude better than is
seen with the DCR" (`GBT_Memo_282.txt:198`) states a large gain in log language, not
"~100×," because the point is a regime change, not a number for later arithmetic.

**Numerals are the default, not absolute.** NGVLA 43 writes "Approximately 25% of
identified science use cases require information on larger spatial scales" (`NGVLA_43.txt
:33`), not "~25%"; GBT 251 gives an exact small count in words — "assume a cycle time of
two seconds, and a one second integration" (`gbt_memo251.txt:279`) — because both read as
narrated, not tabulated, numbers. Use symbols for a number that gets reused in later
arithmetic; words are fine for one that's really being narrated.

Counter-example: "This taper setting yields a robust and significantly improved beam
shape..." — delete "robust" and "significantly" and nothing measurable is left.

## 3. Explicit adopted assumptions, with their direction

When a definition has multiple defensible choices, the corpus usually names them, cites
them, and commits — stating *why*, and *for what requirement* the choice is conservative,
rather than "conservative" as a free-floating virtue.

- "No clear consensus exists... the VLA adopts values of either k = 0.6 or k = 0.8...
  ALMA adopts k = 0.6... In this memo, we adopt k = 0.5 unless otherwise stated."
  (NGVLA_43.txt, §2)
- "For purposes of matching sensitivity with a total power antenna... we make the more
  conservative assumption— in terms of the requirement imposed on the single dish— that
  the SBA can recover scales down much closer to λ/Bmin." (`NGVLA_43.txt:171-174`) —
  conservative *with respect to the single-dish requirement specifically*; a different
  requirement could make the same assumption aggressive.
- "For the sake of specificity many of the calculations and simulations in this memo are
  done at [a reference frequency]." (`NGVLA_43.txt:48-49`) — the motive precedes the
  choice.

This is a structural move for a *new* free parameter or contested definition; a standing
physical constant with one accepted value is just stated, no survey attached.

Counter-example: "We use a robust, well-established definition for our analysis." —
names no alternative, calls the choice "conservative" without saying conservative for what.

## 4. Paired dash asides

The recognizable tic: an aside between subject and verb (or before the subject) set off
by paired em-dashes. Semicolons pair a preference with its real constraint; parentheses
hold units, glosses, hedges. Colons mostly introduce equations and lists, but not only
that.

- "For the simplest simulation— a circular disk of uniform surface brightness at 100
  GHz— I find that the Rev.C core recovers 90% of the input disk flux..." (NGVLA_67.txt)
- "More, smaller antennas would be scientifically desirable...; the fundamental
  constraint is cost." (NGVLA_43.txt)

**A colon can introduce a rhetorical question, not only an equation or list.** NAASC 113:
"– similar to asking: what is the exactly optimal array configuration? Guiding principles
are to avoid holes..." (`naasc-memo-113.txt:242-244`). This is the corpus's one clear
exception to colons-only-for-equations-and-lists — a strong default, not an absolute, and
still a plain rhetorical device rather than a dramatic pause.

Genre: em-dash density varies sharply — GBT_Memo_282 uses almost none, NGVLA_67 and
gbt_memo251 constantly (rates in `corpus-fingerprint.md`). Don't force one in to hit a
quota.

Counter-example: "The array—which was carefully selected—achieves a well-sculpted
PSF—an important property." — three dashes, none paired, no semicolon.

## 5. Equations inside the sentence

Lead-in ending "is"/"is given by"/a colon; display; usually a lowercase continuation
defining symbols; often a limiting-case check or attribution — but not always, and going
straight to the next case is itself a documented pattern, not a lapse.

- "This metric has a maximum value of 1.0, corresponding to perfect fidelity, but is
  unbounded from below." (NGVLA_67.txt) "This is equation 20 of C97." (imfiterrs.txt)

**An equation can be followed directly by the next case, with no gloss.** NGVLA 43's
equation 4 (the two-interferometer time-ratio) is immediately followed by "Another case of
interest is that where one wishes to make a map with a sufficiently large single
dish..." (`NGVLA_43.txt:249-260`) — no "where," no restatement; the symbols were already
defined upstream and the derivation just keeps moving. In a multi-case derivation
section, "every equation gets a gloss" is the wrong rule — the gloss appears when new
symbols are introduced, and is skipped when they aren't.

Symbols are defined inline at first use in five of seven memos; naasc-memo-113 (dense in
symbols) is the exception with a notation table.

Counter-example: "...where the various parameters have their usual meanings." — defers
definition with nothing filled in later, unlike the NGVLA 43 case above.

## 6. Caveats near the claim

One to three sentences, same paragraph or a footnote, stated flatly. Most resolve into a
mitigation or a named test; a genuinely open question is allowed to stay open.

- "Results for S-band and the prime focus receivers are inconclusive; RFI may be a
  factor." (GBT_Memo_282.txt, in the Abstract itself)
- "The optimal choice is likely use-case dependent in ways that can only be addressed by
  detailed simulations." (NGVLA_43.txt) — names the remedy instead of "further research."

**Some caveats are left open rather than resolved.** GBT 251, on using total-power
gradients to estimate anomalous refraction: "Whether this is detectable and usable in the
face of other variable gradients while the telescope is scanning (e.g., the ground)
remains to be seen." (`gbt_memo251.txt:297-305`) — no named test, no mitigation, because
none was available at the time. The habit is proximity and flatness, not that every
caveat resolves.

Genre exception: imfiterrs, a requirements/spec document, gives caveats a dedicated
subsection ("2.3.1 Summary of Caveats and Limitations," eight bullets) because a spec's
caveats are read as a checklist. A design or results memo essentially never does this.

Counter-example: "These results are subject to several limitations, discussed in the
Limitations section below." — announces a caveat without stating it.

## 7. Worked examples and tradeoffs developed in prose

"Consider," bare-imperative, launches a case that usually ends in a named ratio or
concrete numbers. Tradeoffs, when the argument has one, are developed over a paragraph.

- "First consider a survey of a nearby star-forming core." "As a second example,
  consider a blind, large-area Galactic plane survey." (gbt_memo251.txt, §3.1)

**A tradeoff paragraph says where an advantage helps, where it stops helping, and what
remains useful anyway** — not a one-line "X is better for Y." GBT 251's closing section:
collecting area gives the GBT point-source survey speed, "leveraged... into a high point
source survey speed"; but "the GBT does not have a significant competitive advantage in
mapping large areas to find extended objects. Here dish size does not matter once you
fill the beam"; yet "once found, it will be desirable to follow up these extended objects
at higher resolution, and here bolometer arrays on a big single dish are useful."
(`gbt_memo251.txt:814-836`, condensed) — the advantage helps point-source work, stops
mattering once an area is beam-filled, and matters again at follow-up. "Leveraged" here is
the literal engineering sense (one property multiplying another), the corpus's only use
of that word and not the business-jargon synonym for "use" that `anti-patterns.md` flags
as otherwise absent.

"Consider" recurs about 20 times in gbt_memo251 (whose §3 draws on Sandell's draft, per
Provenance above); ngvlatp uses "Assume" instead, having one running calculation rather
than a sequence of cases.

Counter-example: "...this results in a substantial improvement in image fidelity." —
"substantial improvement" is the abstract adjective his examples never end on.

## 8. Plain, dry, occasionally wry; failures reported flatly

Verdicts are understated ("about right," "the lesser of three evils," "somewhat a matter
of taste"). Failures are stated and passed over without apology.

- "I also attempted an independent measurement of LAS using uvmodelfit but encountered
  various problems." (NGVLA_67.txt)
- "It turns out that small, wide-field optical telescopes are much more efficient for
  this purpose." (gbt_memo251.txt) — quietly undercuts the memo's own advocacy, reported
  flatly.

Genre: wryness is more frequent in narrative results memos (NGVLA_67, gbt_memo251) than
tight derivation notes, simply because a long procedural section gives a method more
chances to visibly fail partway through. Essentially absent from an Abstract except as a
plain hedge.

Counter-example: "Unfortunately, this did not perform as well as hoped, highlighting the
need for further investigation..." — hedges the failure itself, names no test.

## 9. First person, honestly attributed

"We" is the default in a co-authored memo, "I" in a genuinely single-author one — but
authorship, not narrative preference, decides which, and one single-author memo runs
almost entirely "we" anyway.

- "I mostly follow the notation of C97." (imfiterrs.txt) "...it is difficult to consider
  every possible project, and so I have only examined a few clear areas of great current
  interest." (gbt_memo251.txt) — "I" surfaces to own a scope decision in an otherwise
  "we"-heavy memo (36 "we" vs. 2 "I").

**GBT 251 is single-author and mostly "we."** Its Abstract: "We examine the science which
can be done with bolometer arrays on the GBT... We identify a number of areas..." (single
byline, Brian S. Mason). "Authorship determines pronoun" is not quite the rule — "we" can
mean an institutional voice even from one author, kept for shared-convention sentences,
while "I" marks a personally accountable moment. Match a draft's existing pattern rather
than deriving one from the byline alone.

**Second person ("you") is rare, but real, in informal analysis prose.** GBT 251, inside
worked examples: "if you remove all peaks brighter than 30 µJy the residual source
confusion is..."; "...large telescopes have an advantage over small telescopes since you
get to clean down to the deeper level..." (`gbt_memo251.txt:230-255`). Essentially absent
from the design/methods memos; not a default register, but available for a calculation
the reader could redo themselves.

Counter-example: "The analysis presented herein was conducted using..." — passive
specifically to avoid saying who did what; he would write "I ran" or "we ran."

## 10. Endings on substance

The last body sentence is usually a hedged practical conclusion or caveat, and "In
conclusion" is essentially never used — but a Conclusions section, when one exists, can
open by briefly restating what was done before it adds anything new.

- "Conversely, the "enhanced core" configuration would suggest that modest-scale focal
  plane arrays would be desirable..." (ngvlatp.txt, literal last sentence)
- "Finally, it's worth noting that while this is a continuum only simulation— important
  elements of the scripts probably won't work for cubes— it is in practical terms most
  indicative of one channel of a spectral line use case..." (NGVLA_67.txt)

**A Conclusions section can open on a plain restatement of the abstract.** NGVLA 43's
"§7 Discussion & Conclusions" begins: "We have presented a design for a short baseline
array that complements the ngVLA 18m array and fulfills the spatial frequency coverage
requirements..." (`NGVLA_43.txt:312-314`) — close kin to the Abstract. What follows
immediately, though, is new arithmetic (the SBA/total-power time ratios, restated with
numbers, and a comparison to Frayer 2017). The restatement is a one-sentence hinge back
into the argument, not the section's payload.

Elsewhere a Conclusions section is prose plus a bulleted list of findings, each bullet
paragraph-length with its own number and caveat (NGVLA_67 §Conclusions). Bullets are
never one-line takeaways.

Counter-example: "In summary, this memo has presented a comprehensive framework..." —
restates the abstract with no new number, uses "In summary," names no future test.

## Habits the first draft of this skill underweighted

The pre-audit draft built its checklist mostly from prohibitions and equation/caveat
mechanics, and underweighted:

- **Purpose stated before the procedure it justifies.** "For the sake of specificity...
  " (`NGVLA_43.txt:48-49`, rule 3) states *why* a choice is being made one sentence
  before making it, rather than trusting the reader to infer the motive — prefer this to
  "In order to..." framing that states a purpose without saying what work it does.
- **Assumptions conservative with respect to a named requirement** (rule 3,
  `NGVLA_43.txt:171-174`), never generically cautious.
- **Tradeoffs developed over a paragraph** that says where an advantage helps, stops
  helping, and remains useful anyway (rule 7, `gbt_memo251.txt:814-836`).
- **Comfort with brief restatement, contextual introductions, and unresolved judgments**
  (rule 10's Conclusions counter-example, rule 6's open caveat): the corpus isn't
  allergic to summarizing itself or leaving a question open, provided the restatement
  carries new arithmetic and the open question is real, not a rhetorical hedge.

## Paragraph architecture and rhythm

**Shape.** Claim → evidence (citation or arithmetic) → numeric consequence → optional
caveat, front-loaded. Example (`NGVLA_43.txt`, §2): claim — "It is typically the case,
however, that practical performance at these largest scales is not very good." — evidence
— "Wilner & Welch (1994) point out that a baseline of length Bmin will only measure 3% of
the total flux density..." — then survey-then-commit (rule 3).

**Length by genre.** Derivation note (ngvlatp): 3-8 sentences. Design/methods memo
(NGVLA_43, naasc-memo-113): 6-12 sentences, single-sentence transitions the only short
paragraphs. Results/narrative memo (NGVLA_67, gbt_memo251): 8-20 sentences, short
paragraphs reserved for one sharp point. Requirements spec (imfiterrs): paragraphs shrink
around itemized material — the one place bullets substitute for prose. Equations and
figures are grammatical constituents of the paragraph, not a break in it.

**Rhythm** is bimodal by design: short declaratives beside long semicolon- or em-dash-
chained sentences, mixed within one paragraph rather than grouped — see
`corpus-fingerprint.md` for reproducible sentence-length percentiles. A paragraph of
uniformly medium sentences reads as generic here; break the pattern rather than smoothing
every sentence to one length.

## Hedging vocabulary, openers, and citation conventions

Hedges are specific and quantified, not vague filler — a number or named mechanism rides
along, e.g. "not surprisingly, are poor" / "presumably because the emission is simple,
bright..." (both NGVLA_67.txt): the habit is hedge-word-immediately-followed-by-
mechanism, not any particular hedge word. "k is a constant of order unity" (NGVLA_43.txt)
and "a factor of order unity" (naasc-memo-113.txt) recur verbatim years apart, though see
Provenance on shared authorship between those two memos. Avoid stacking two or three
hedges in one clause; see `corpus-fingerprint.md` for rates, not a quota to hit.

Recurring openers: "Note that" (bare flag, then substance); "Consider"/"Assume [X]" (rule
7); "Here" (symbol right after an equation); "Generally" (scene-set, then narrow); "As
previously noted" (backward signpost, instead of a forward roadmap).

Citations are author-year, never bracketed/numbered; a heavily reused source gets a
working abbreviation ("Condon (1997, hereafter C97)" → "equation 20 of C97"); internal
memo numbers are cited inline as load-bearing information, e.g. "Carilli et al. (2020,
ngVLA memo 82)."

**Captions** are usually full sentences in body register, enumerating panels and often
ending on an interpretive clause. But a bare noun-phrase caption also occurs — NGVLA 43's
Table 1: "Table 1: Ratio of integration times for Low-Resolution complements to different
higher-resolution capabilities." (`NGVLA_43.txt:287`), no enumeration, no reading
instruction. Length scales with how much interpretation the reader needs, not a fixed
template.
