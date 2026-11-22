# Anti-patterns and rewrites

Part 1 is the negative space — things the corpus essentially never does, with the actual
exceptions named and located rather than asserted away. Part 2 is ten before/after
rewrites of agent-written memo prose, used only to illustrate style; each pair now
carries identical facts and numbers, so the only difference is style. Part 3 warns
against both under- and over-imitation.

## Part 1: what he essentially never does — and the exceptions

Every item below is a strong, verified default, not an absolute; where the corpus itself
contains a counter-example it is named and located.

- **"In summary" / "In conclusion" / "utilize."** 0 grep hits for any, case-insensitive.
  A Conclusions section may still open on a brief restatement of the abstract before
  adding anything new (`style-guide.md` rule 10); he writes "use," never "utilize."
- **A roadmap paragraph.** Not a reused template, but not absent: gbt_memo251's
  Introduction runs a genuine multi-sentence roadmap ("We begin with a general
  consideration... Next we look in detail... Finally we summarize our conclusions...",
  `gbt_memo251.txt:65-73`), given once at the end of the Introduction, never repeated at
  each section head.
- **A bulleted executive summary.** naasc-memo-113's "1 Executive Summary" is continuous
  prose near-duplicating the Abstract, not a bulleted takeaway list.
- **Decorative adjective triads** ("robust, scalable, and efficient"). Lists run to
  whatever count the argument needs, never padded to three for cadence. Genuine
  three-part technical enumerations are common and fine — the target is the decorative,
  content-free triad, not enumeration itself.
- **"It should be noted that" / "it is worth mentioning that."** 0 hits. His flag is a
  bare "Note that"/"Note:", immediately followed by content.
- **Sentence-opening "Importantly," / "Crucially," / "Notably,"** Not observed as
  capitalized openers. The corpus has "more importantly" (mid-sentence, gbt_memo251) and
  "crucially important" as a plain adjective phrase ("It is crucially important for a
  telescope to be able to form accurate images...", `NGVLA_67.txt:214`) — ordinary
  modifiers, not stock filler. State the number instead of a bare "Importantly,".
- **"Leverage," "comprehensive," "seamless," "paradigm," "delve," "holistic," "pivotal,"
  "key insight."** Nearly all verified absent. "Comprehensive" appears once, non-
  self-praise (`imfiterrs.txt:48-49`); "leverage" twice, literal-engineering sense only
  ("this is leveraged... into a high point source survey speed,"
  `gbt_memo251.txt:814-817`) — never the business-jargon synonym for "use."
- **Self-congratulatory adjectives** ("novel," "unprecedented," "state-of-the-art").
  Verified absent. **"Groundbreaking"** occurs once, describing a hypothetical future
  instrument, not a reported result (`gbt_memo251.txt:947`); it and "crucially important"
  (above) never describe the author's own reported result — their existence licenses
  neither as praise for a finding of the current draft. The most he says about his own
  finished work is "convenient," "reasonable," "modest," "sufficient," "well suited."
- **"The author" as a dodge for "I."** Absent from body prose; the one hit is the
  Acknowledgements idiom itself: "...The author thanks Bill Cotton, Don Wells, and Fred
  Schwab..." (`gbt_memo251.txt:960-963`) — a genre idiom for that paragraph type only.
- **Second-person "you."** Rare but real — 9 hits, 6 in gbt_memo251, informal asides
  inside worked examples: "if you remove all peaks brighter than 30 µJy the residual
  source confusion is..." (`gbt_memo251.txt:230-255`). Essentially absent from the
  design/methods memos; reserved for a calculation the reader could redo themselves.
- **Exclamation points.** One hit, a mid-derivation parenthetical, not excitement:
  "...(not the R.A. axis!)" (`imfiterrs.txt:60-61`) — the same ten-line stretch that has
  the "comprehensive" exception above (`imfiterrs.txt:48-49`). Treat as unavailable.
- **A section titled "Limitations," "Caveats," or "Future Work."** Not observed in six of
  seven memos; caveats travel with the claim (`style-guide.md` rule 6). The exception is
  imfiterrs's itemized caveat subsection, apt for that spec genre's checklist need.
- **"Further research is needed."** Absent as that phrase; every open question is either
  a named test or, per rule 6, left genuinely open ("remains to be seen,"
  `gbt_memo251.txt:297-305`) rather than padded with a platitude.
- **Numbered bracket citations.** Not observed; always author-year or a named memo/ticket.
- **Bold or italic emphasis in running prose.** The only bolding found (NGVLA_67, Table
  4) marks the best numeric result per row, functional not rhetorical. Caveat: these
  sources are pdftotext plain-text extractions, which strip all formatting — plain text
  cannot establish that bold/italic is genuinely absent from the original PDFs, only that
  it isn't visible here; the emphasis question is untested, not settled.
- **A Results section decoupled from Discussion**, discussing only by pointing at a
  table. Not observed — Discussion re-derives the headline arithmetic in prose even when
  a table already has the numbers.

## Part 2: before/after rewrites

Numbers are invented for demonstration, not real ngVLA/GBT results. Each pair states
identical facts and figures; the "before" is bloated, hedge-padded, generic-LLM prose,
the "after" a plausible rendering of the voice in `SKILL.md`/`style-guide.md`. "After"
dashes are paired asides (`word— aside— word`) or absent — never a single spaced em-dash
for dramatic pause, itself a generic-LLM tic the corpus doesn't use.

**1. Taperability curves**
Before: "We present a comprehensive analysis of the taperability curves for the ngVLA
Core and Spiral subarrays. The Core subarray's inefficiency factor remains robustly below
1.2 out to approximately 0.5 arcseconds before rising steeply, whereas Spiral exhibits a
more gradual but ultimately more significant degradation, reaching 1.2 by approximately
0.3 arcseconds and 2.5 by 0.15 arcseconds — roughly a factor of two worse than Core at the
same resolution. This is not unexpected, as Spiral's baseline distribution is
comprehensively less centrally concentrated, so reaching a given fine resolution via
tapering necessarily discards a larger fraction of the short baselines. Overall, the
optimal curve is a function of the desired resolution, not a blanket preference."
After: "The Core taperability curve is flat to ∼ 0.5″ (eta < 1.2), then rises steeply;
Spiral instead degrades gradually, reaching eta = 1.2 by ∼ 0.3″ but eta = 2.5 by 0.15″,
roughly a factor of two worse than Core at the same resolution. This is expected:
Spiral's baseline distribution is less centrally concentrated, so reaching a given fine
resolution by tapering discards a larger fraction of the short baselines. Which curve to
use is therefore resolution dependent, not a blanket preference for one subarray."
- Rule 1 (a number, not "comprehensive analysis"); rule 2 (numbers replace vague
  adjectives); rule 10 (no "Overall" wrap-up).

**2. PSF sidelobes / beam sculpting**
Before: "The point spread function exhibits significant near-in sidelobes at an
aggressive robust value such as -1, where the skirt sidelobe reaches a substantial 12% of
peak, well above the roughly 5% threshold memo 121 recommends for imaging. To mitigate
this, we recommend a more conservative setting such as robust = 0, which reduces the
sidelobe to a much-improved 4% of peak at the cost of approximately 15% coarser
resolution. For point-source detection the messier PSF is acceptable, since the
additional sensitivity is judged worth the tradeoff; for imaging, the sidelobe constraint
is the dominant consideration, favoring robust = 0 or a small taper."
After: "At robust = -1 the near-in sidelobe (the first \"skirt\" ring) sits at 12% of
peak, well above the ∼ 5% threshold memo 121 adopts for imaging use; at robust = 0 it
drops to 4%, at a cost of ∼ 15% coarser resolution. For a point-source detection use case
the messier PSF is fine: the extra sensitivity is worth it; for an imaging use case the
sidelobe constraint dominates and robust = 0 (or a small taper) is better."
- Rule 2 (12%, 4%, 15%, not "significant"); rule 4 (semicolon pairs preference and
  constraint); rule 6 (caveat resolves into a named decision).

**3. Integration time estimates**
Before: "A thorough evaluation of the integration times required to reach 10 µJy/beam
shows Subarray A needs a significantly shorter approximately 3.2 hours, versus Subarray
B's approximately 7.4 hours — roughly 2.3 times longer — making A considerably more
efficient. This advantage arises because A has approximately 30% more antennas at the
relevant baseline range, more than compensating for a Tsys approximately 10% higher than
B's. A comprehensive antenna-hours assessment tells a different story, however, with A
costing approximately 96 antenna-hours against B's 89."
After: "Subarray A reaches 10 µJy/beam in 3.2 hours; Subarray B needs 7.4 hours for the
same rms, 2.3× longer, because A has 30% more antennas at the relevant baseline range
even though its Tsys is 10% higher. Antenna-hours tell a different story: A costs 96
antenna-hours against B's 89, so the choice depends on whether wall-clock time or
antenna-hours is the binding constraint."
- Rule 2 (2.3×, antenna-hours shown inline); rule 7 (ends on a stated comparison).

**4. Subarray selection**
Before: "Our comprehensive evaluation identifies three candidates — Core, Spiral, and
Main — capable of the required 0.3 arcsecond resolution at 30 GHz. Main is excluded on
largest-angular-scale grounds: its SBA-free minimum baseline yields θLAS of only
approximately 8 arcseconds, significantly short of the 15 arcseconds the science case
requires. Of the rest, Core is superior on antenna-hours (approximately 96 versus
Spiral's 140) for the same sensitivity; Spiral would only be preferable if Core could not
meet the imaging PSF constraint at this resolution, but it does, with Core's sidelobe
reaching only approximately 4% against a threshold of 5%."
After: "Three subarrays meet the 0″.3 resolution requirement at 30 GHz: Core, Spiral, and
Main. Main is ruled out on LAS: its SBA-free minimum baseline gives θLAS ∼ 8″, short of
the 15″ the science case needs. Between Core and Spiral, Core wins on antenna hours (96
vs. 140) at the same sensitivity; Spiral would only be preferred if the imaging PSF
constraint could not be met by Core at this resolution, which it can (skirt at 4%,
threshold 5%)."
- Rule 3 (eliminate a candidate on a named criterion, then commit); rule 2 (θLAS,
  antenna-hours, skirt fraction all numbered).

**5. Sensitivity calculator**
Before: "The calculator utilizes a comprehensive model of Tsys and aperture efficiency
from the memo-96 receiver tables to compute rms as a function of integration time. We
have validated its outputs against independent calculations to ensure accuracy: for the
30 GHz case examined, it agrees with an independent hand calculation via the radiometer
equation to within approximately 3%, consistent with the calculator's own stated
systematic floor. Given this agreement, it was used as-is rather than re-deriving Tsys,
since that would not change the result at the third significant figure."
After: "The calculator combines Tsys(freq) and aperture efficiency from the memo-96
receiver tables to give rms(t_int); for the 30 GHz case checked here, it agrees with a
hand calculation using the radiometer equation to within 3%, consistent with the
calculator's own stated systematic floor. I use it as-is rather than re-deriving Tsys,
since that would not change the third significant figure."
- Rule 2 (3%, radiometer equation named); rule 9 ("I use it"); rule 8 (dry verdict, not
  "validated... to ensure accuracy").

**6. Single-dish vs. interferometer comparison**
Before: "A single dish recovers all spatial scales up to its primary beam, at a
resolution set by diameter D; an interferometer achieves superior resolution but is
fundamentally blind above roughly λ/Bmin (for the SBA, approximately 33 arcseconds at 100
GHz). A holistic combination (feather or joint deconvolution) provides the best of both
worlds: in the disk-simulation test, SBA alone achieves only approximately F3 ∼ 30%
fidelity, while SBA plus 18m total power achieves a substantially improved F3 ∼ 94%. The
fundamental constraint is telescope time, since total power integrations run
approximately 5 times longer than the data they complement."
After: "A single dish recovers all spatial scales up to its primary beam, at a
resolution set by D; an interferometer resolves finer structure but is blind above
λ/Bmin (for the SBA, θLAS ∼ 33″ at 100 GHz). Combining the two (feather, or a joint
deconvolution) recovers both: in the disk-simulation test, SBA alone gives F3 ∼ 30%
image fidelity, SBA+18m total power gives F3 ∼ 94%. The fundamental constraint is
telescope time: total power integrations run ∼ 5× longer than the data they
complement."
- Rule 4 (parenthetical gloss, echoing "the fundamental constraint is cost"); rule 2
  (θLAS, F3 replace "excellent"/"best of both worlds").

**7. Largest angular scale (LAS)**
Before: "There is ongoing debate about the most appropriate LAS definition: the VLA
adopts k somewhere between 0.6 and 0.8 depending on configuration, ALMA adopts k = 0.6,
and ngVLA memo 67 adopts k from 0.5 to 0.85 from disk simulations, coarser for the SBA
than the core. For this analysis we adopt a standard definition widely used in the
literature, specifically k = 0.6 (θLAS = 0.6λ/Bmin) unless stated otherwise, since this
matches the ALMA convention and the subarrays considered are comprehensively similar to
ALMA in short-spacing distribution."
After: "No clear consensus exists in the literature for how θLAS should be defined:
the VLA adopts k = 0.6-0.8 depending on configuration, ALMA adopts k = 0.6, and memo 67
adopts k = 0.5-0.85 from disk simulations, coarser for the SBA than for the core. This
analysis adopts k = 0.6 (θLAS = 0.6λ/Bmin) unless stated otherwise, matching the ALMA
convention since the subarrays considered here are ALMA-like in short-spacing
distribution."
- Rule 3 (names the competing values and sources, then commits with a stated reason,
  not an unnamed "standard definition").

**8. CLEAN masking / imaging results**
Before: "Four strategies were evaluated in a comprehensive fashion: a fixed circular
mask, auto-multithresh at default parameters, auto-multithresh tuned (sidelobethreshold =
2.0, noisethreshold = 4.25), and a manual mask from the input model. Default
auto-multithresh achieves F3 = 0.84; tuned auto-multithresh gives a meaningfully improved
F3 = 0.91. The tuned algorithm was selected as the best overall balance among strategies
available for a real, unknown source, even though the manual mask technically performs
slightly better still, at F3 = 0.93, since it cannot be built without prior knowledge of
the true source."
After: "Four masking strategies were tried: a fixed circular mask, auto-multithresh at
default parameters, auto-multithresh tuned (sidelobethreshold=2.0,
noisethreshold=4.25), and a manual mask from the input model. Tuned automasking gives
the best fidelity (F3 = 0.91 vs. 0.84 default), though this is a question of the lesser
of three evils: the manual mask does slightly better (F3 = 0.93) but is not available
for a real, unknown source."
- Rule 7 (the actual cases tried, ending in numbers); rule 8 ("lesser of three evils");
  rule 6 (manual mask's limitation named at once).

**9. Antenna-hours / cost tradeoff**
Before: "There is an inherent tradeoff between minimizing wall-clock time and total
antenna-hours. Once N_ant varies across candidates, doubling the antenna count roughly
halves the required integration time, since sensitivity scales as the square root of
N_ant times integration time, while total antenna-hours (the product of the two) remains
essentially unchanged, since the 1/N_ant time scaling and the N_ant antenna count cancel.
A more comprehensive cost-benefit analysis would be valuable future work; for now this is
an operational choice rather than a question with one physically preferred answer."
After: "Minimizing wall-clock time and minimizing antenna-hours pull in opposite
directions once N_ant varies across candidates: doubling the antenna count roughly
halves integration time but leaves antenna-hours unchanged (time ∝ 1/N, antenna-time ∝
N × 1/N; the antenna-hour cost stays flat because sensitivity scales as √N·t). Which
to minimize is an operational choice, not a physics one, and this routine reports both
rather than picking a winner."
- Rule 2 (scaling arithmetic shown inline); rule 6 (names the choice instead of "would
  be valuable future work").

**10. Robust weighting / taper choice**
Before: "More negative robust values yield finer resolution at the cost of sensitivity,
while natural weighting with an outer taper can reach the same coarse resolution — say
0.5 arcseconds — with a significantly better inefficiency factor of approximately eta =
1.3, versus eta = 1.8 for the equivalent robust-only route, since tapering retains more
weight on the short baselines. The taper route, however, cannot go finer than the
natural-weighting beam, whereas robust can, at the cost of an increasingly degraded PSF
skirt as robust becomes more negative. For a coarse, point-source request the taper route
is the more cost-effective choice; for a fine, imaging request robust is the only viable
option, and its PSF quality must be checked against the sculpting threshold."
After: "Two routes reach the same coarse beam: natural weighting plus a uv-taper, or
Briggs robust alone. The taper route costs less in eta (1.3 vs. 1.8 at 0.5″) because it
keeps more of the short baselines' weight, but it cannot go finer than the natural
beam; robust can go finer than natural but degrades the PSF skirt faster with
increasing negative robust. For a coarse, point-source request, taper is the cheaper
route; for a fine, imaging request, robust is the only route available, and its PSF
cost has to be checked against the sculpting threshold."
- Rule 3 (two named routes, compared, then a rule for which to pick); rule 6 (caveat
  resolves into a named check, not left open).

## Part 3: do not over-imitate

Things genuinely in the corpus that should not be reproduced by default:

- **Uncorrected typos** ("consquently," "dependens," "interchangable," "the the"), stray
  "eg" beside "e.g." in the same document, and **inconsistent unit spacing** ("18m" next
  to "60 meters"). Artifacts of unpolished, un-copyedited internal memos — pick one clean
  convention per document rather than reproducing the drift. Arcsecond marks are further
  mangled by pdftotext specifically, not by him — never reproduce "1700 .3" as his
  notation; the underlying convention is "17″.3".
- **I/we drift inside one memo** without accountability reason. He does this
  (`style-guide.md` rule 9) only when "I" marks a genuine personal judgment or admitted
  error, and **genuine grammatical slips** (gbt_memo251: "The above is may be a
  conservative estimate") are evidence of low copy-editing pressure, not part of the voice.
- **The single exclamation point, single "the author," single "groundbreaking."**
  Documented in Part 1 as rare, real exceptions, each once or twice in ~34,600 words in a
  specific local context. Their existence doesn't license using them at will.

Warning against caricature — a memo with any of the following reads as parody:

- An em-dash in every sentence. Real density is roughly 2 per 1000 words even in the
  dash-heaviest memos; most sentences have none.
- A forced "Consider" or "Note that" opening every paragraph. Real devices, but a handful
  of times per memo, not a structural tic.
- Manufactured wryness — a "the lesser of three evils"-style aside where there's no
  genuine tradeoff to be wry about. His wry lines land because they report a real,
  specific finding.
- Stacking multiple hedges or em-dash asides in one sentence to "sound like him." One
  device per sentence, at most.
- Treating every rule as mandatory in every genre. A short derivation note has no
  Conclusions section, no citation survey, and few asides; forcing all ten habits into a
  three-paragraph memo produces something stiffer than anything in the corpus.

**These are optional tendencies.** Preserve the current draft's register. Use quantities
only when supplied or derivable; leave unmeasured effects unquantified. Add asides,
wryness, comparisons, and convention surveys only when the argument calls for them. No
punctuation or phrase quotas.
