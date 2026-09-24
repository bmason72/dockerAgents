# Structure and genres

Four genres appear in the seven-memo corpus. For each: observed shape, a skeleton built
from the real extracted headings, then cross-genre banks of openers, closers, abstracts,
equations, captions, citations, and version-history/acknowledgements. Sources:
`myWriting/txt/*.txt` (pdftotext; arcsecond marks mangled as e.g. "1700 .3" for "17″.3" —
fixed below when quoted; genuine typos flagged `[sic]`) and `memo/main.tex`. Section-
opening sentences and the full function-indexed quotation bank live in
`references/exemplars.md`, not here.

## Genre table

| Genre | Memos | Length | Abstract? | Heading style | Version history | Appendices | Footnotes | First person |
|---|---|---|---|---|---|---|---|---|
| Short derivation note | ngvlatp | ~1,000 words, no figures | No (opening paragraph functions as one) | None — unbroken prose+equations | None | None | None | "we" (co-authored) |
| Analysis/design memo | NGVLA 43, NGVLA 67, GBT 282, NAASC 113 | 1,600-8,300 words | Yes, labeled "Abstract" | Numbered `\section`s, one level of subsections (NGVLA 67 also uses `5.1`, `5.2`) | Dated block under the title (NGVLA 43, 67) *or* a "Revision History" appendix (NAASC 113) *or* a two-line stamp under the title (GBT 282) | NGVLA 43: config/CASA-howto/derivation, three; NGVLA 67: one runnable-code appendix; GBT 282: one figure-only appendix | NGVLA 43: 1; NGVLA 67: 9 (real content, incl. an erratum); GBT 282: 0; NAASC 113: 2 | NGVLA 43 & NAASC 113: "we" throughout; NGVLA 67: "I" dominant; GBT 282: "I"/"we" coexist |
| Requirements/spec note | imfiterrs | ~2,700 words | No (problem-statement opening) | Three-level numbered (`2.2.1`), "This section is not part of the specification" disclaimers | None | None (§3 functions like one) | 3 | "I" throughout, single-author |
| Science-case memo | GBT 251 | ~12,000 words, 6 sections + appendix | Yes, short (3 sentences) | Numbered sections/subsections, informal title-block stamp | Two-line stamp under title | One (competing-instrument compendium, bracketed grey-lit cites) | 0 (asides inline) | "we" dominant; "I" exactly twice, both accountable moments |

## Skeletons by genre

### Short derivation note (ngvlatp)

No headings at all — one continuous argument, ~9 paragraphs.

1. Motivating paragraph (goal + the two configurations under study), 2 sentences.
2. Setup assumptions, bare imperatives: "Assume equal efficiencies, system temperatures
   etc."; "Assume identical pointing strategies for the instruments..."; "Assume the
   single-dish beam FWHM is given by...".
3. Derivation of the effective-baseline-count formalism, ~4-6 equations, each with an
   immediate symbol gloss.
4. A single results table.
5. Two-sentence interpretive discussion (the memo's actual ending).
6. References.

### Analysis/design memo

Real heading list, NGVLA 43 (verbatim):
```
1  Introduction
2  Largest Angular Scale, Spatial Frequency Overlap, and Field of View
3  Design Criteria & Process
4  Short Spacing Array Reference Design
5  Sensitivity Analysis
6  Other ngVLA Configurations
7  Discussion & Conclusions
References
A  Appendix: ngVLA Short Baseline Array Reference Configuration
B  Appendix: CASA Simulations
C  Appendix: Derviations & Formulae   [sic]
```
Skeleton: Abstract (compressed narrative) → Introduction (states the reference design
and its cost driver, ends on a signpost sentence) → LAS/FOV section (survey-then-commit
on a free parameter, here `k`) → Design Criteria (numbered in-prose list) → Reference
Design (hardware spec, numbers, a figure) → Sensitivity Analysis (the core derivation,
equations, a results table) → Other Configurations (shorter comparative section) →
Discussion & Conclusions (re-derives headline numbers with the arithmetic shown, then
caveats, then a forward-looking close) → References, then three appendices.

The other three vary the same shape: NGVLA 67 orders itself narrative rather than
classical IMRaD — Introduction, LAS analysis, mosaic simulation, fidelity metrics,
Procedures (real war stories), then Results — previewing findings in the Abstract and
again mid-Procedures. GBT 282 is short: Introduction, a 5-item Method, a bulleted
Results, one figure-only appendix, no Conclusions heading. NAASC 113's Abstract is
followed almost immediately by "1 Executive Summary," repeating it near-verbatim for two
sentences before continuing — an observed quirk in this one memo, not a default.

### Requirements/spec note (imfiterrs)

Real heading list (verbatim):
```
1    Assumptions
2    Straightforward Approach
     2.1    Uncorrelated Pixel Noise
            2.1.1  Heuristic          ["This section is not part of the specification"]
     2.2    Correlated Pixel Noise
            2.2.1  Definition of the Noise Correlation Scale   [same disclaimer]
     2.3    Implementation
            2.3.1  Summary of Caveats and Limitations
3    More General Approach              ["This section is not currently part of the specification"]
```
Skeleton: problem statement naming CASA tickets, a numbered list of what's wrong → §1
Assumptions, a bulleted list of preconditions → §2 the derivation proper, dense equation
sequence with symbol-definition sentences after each (§2.1.1/§2.2.1 marked non-normative)
→ §2.3 Implementation, pseudocode-register spec ("If NOISEFWHM has a non-null, positive
value, set θN equal to this value...") → §2.3.1, the corpus's one itemized caveat list
(the exception to "no Limitations section") → §3 an open extension, no closing paragraph.

### Science-case memo (GBT 251)

Real heading list (verbatim):
```
1  Introduction
2  Generalities
   2.1  Bolometer Arrays on the GBT
   2.2  Mapping Speeds
   2.3  Angular Resolution & Confusion
   2.4  Arrays & Anomalous Refraction
3  Stellar & Planetary Systems  (4 subsections)
4  Galaxy Clusters & the Sunyaev-Zel'dovich Effect
5  The Origin & Evolution of Galaxies
6  Summary & Conclusions
A  Appendix: Other Instruments
```
Skeleton (~12,000 words): Abstract (3 sentences) → Introduction (orienting fact, then the
memo's one explicit roadmap paragraph, below) → Generalities (instrument description,
mapping-speed math, confusion-limit theory, one open-risk subsection §2.4 that ends
unresolved) → three long science sections (§3-5), each a sequence of "Consider X" worked
examples comparing projected numbers to a literature number — the bulk of the memo →
Summary & Conclusions (prose recap, a bulleted "highlights" list, a closing risk
paragraph) → Acknowledgements → Appendix A → References.

The roadmap paragraph's first sentence: "The purpose of this memo is to review the
scientific justification for these instruments and assess their likely scientific
impact." It previews all four science sections and the conclusion (§1, ~lines 65-73) —
the corpus's one paragraph-length roadmap, not a template to reuse by default.

## Openers

First sentence of each of the seven memos, verbatim (Abstract's first sentence where one
exists):

1. **ngvlatp:** "The goal of this memo is to estimate the integration times that would be
   required to match the surface brightness sensitivity of two representative NGVLA
   configurations with single dish (total power) measurements that use a representative
   variety of antenna diameters."
2. **imfiterrs:** "The CASA task IMFIT fits elliptical Gaussians to image data."
3. **GBT 282:** "I have analyzed the past three semesters of archival GBT data and
   quantified the limiting sensitivity of the GBT receivers for continuum measurements
   using the DCR backend."
4. **NGVLA 43:** "We present the reference design for an ngVLA Short Baseline Array (SBA)
   comprising 19 6m antennas and 4 18m total power antennas."
5. **NGVLA 67:** "I have quantified the imaging performance of the ngVLA core, the Short
   Baseline Array (SBA), and the two used jointly together for use cases involving
   imaging spatially extended science targets."
6. **NAASC 113:** "We derive some basic considerations relating combining synthesis
   observations made with different arrays, and their relation to single dish imaging."
7. **GBT 251:** "We examine the science which can be done with bolometer arrays on the
   GBT, considering both the Penn Array (a 3mm, 64 pixel bolometer array current under
   construction at the University of Pennsylvania) and a notional 6400 pixel array."
   (How individual body sections open — a related, distinct habit — is in
   `exemplars.md`, "Opening a section.")

## Closers

Last substantive sentence(s) of each memo, verbatim (before References/Acknowledgements):

1. **ngvlatp:** "Conversely, the “enhanced core” configuration would suggest that
   modest-scale focal plane arrays would be desirable to provide total power data that
   usefully complements NGVLA data in a reasonable integration time." — straight into
   References, no closing ritual.
2. **imfiterrs:** "Test the applicability of the generalized noise correlation
   correction proposed here with Monte-Carlo simulations of several cases (fix component
   position; fix component size; fix component size and position)." — an open to-do
   list, no concluding paragraph.
3. **GBT 282:** "Nevertheless, for receivers other than the Ka-band receiver, these total
   power results are indicative of the best sensitivity which can be expected in
   practice with existing receiver architectures and optical signal modulation schemes
   (scanning, nodding subreflector nodding) on the GBT." — hedged and scope-limited.
4. **NGVLA 43:** the actual last two sentences, not just the recommendation before them:
   "It is essential that any telescope subsystems be reviewed with total power specific
   issues in mind. This includes optics, antenna drive and servo requirements, stability
   of IF and electronics systems, and the suitability of backend electronics."
5. **NGVLA 67:** "Finally, it’s worth noting that while this is a continuum only
   simulation— important elements of the scripts probably won’t work for cubes— it is in
   practical terms most indicative of one channel of a spectral line use case in that
   there is no guarantee that ngVLA TP will provide robust and sensitive continuum
   information, similar to the current situation with ALMA." — em-dash aside, hedge, and
   a forward-looking caveat in one sentence.
6. **NAASC 113:** "Here again, a detailed numerical application of their results to the
   observing cases we consider here would be useful." — names a future test rather than
   "further research is needed."
7. **GBT 251:** "Mapping speeds do not take into account observing overheads; the
   on-the-fly techniques likely to be employed by arrays on large telescopes should come
   reasonably close to achieving this." — the document's literal last sentence, terse.

**Conclusions-section construction**, where one exists:
- **NGVLA 43 §7** opens "We have presented a design for a short baseline array that
  complements the ngVLA 18m array..." and restates the abstract's headline ratios before
  turning to new caveats — a Conclusions section may briefly restate findings.
- **NGVLA 67 §7** opens flat, "The major conclusions of this work are as follows:", then
  seven paragraph-length bulleted findings, each with its own caveat.
- **GBT 251 §6** is prose first, then bulleted verdicts per science case, then a closing
  paragraph naming four engineering risks and declining to recommend the instrument.
- **GBT 282** and **imfiterrs** have no concluding paragraph at all.

## Abstracts

Full text, quoted verbatim (arcsec marks fixed):

**GBT 282** (5 sentences): "I have analyzed the past three semesters of archival GBT data
and quantified the limiting sensitivity of the GBT receivers for continuum measurements
using the DCR backend. I find typical fractional gain fluctuations of ∆G/G ∼ 5 × 10−4 at
5 Hz. This corresponds to a limiting RF bandwidth, at which gain fluctuation noise equals
the radiometer noise in 0.1 sec, of ∼ 40 MHz. There is evidence for considerably
different levels of gain stability between receivers, with L and Ku band showing the
best stability, and X and C-band showing the worst stability. Results for S-band and the
prime focus receivers are inconclusive; RFI may be a factor." — motivation/method →
simplest headline number → a harder comparative result → a null-result caveat, stated
plainly, as the last sentence.

**NGVLA 43** (5 sentences): "We present the reference design for an ngVLA Short Baseline
Array (SBA) comprising 19 6m antennas and 4 18m total power antennas. Under the most
conservative assumptions the SBA interferometer will provide good supporting data for the
ngVLA with total integration times 2.8× those of the ngVLA itself, and with total power
integration times 4.9× those of the main ngVLA array. We also consider stand-alone total
power options, and find that other things being equal a 50m-100m single dish can provide
similar supporting data as the SBA as a whole in comparable integration times: 2.2× to
4.9× the ngVLA main array integration time. Given reasonable expectations of the
distribution of requested science use cases these approaches are viable options to
provide the larger spatial scale information that are required by 20% − 30% of
identified ngVLA science use cases." — the design → simplest result → a
harder/alternative case → scope-qualified bottom line, with the hedge built into the
closing claim ("given reasonable expectations," "viable options") rather than appended
after it.

Both: motivation → simplest result → harder result → null-result-or-caveat, with the
caveat sitting *inside* the abstract, not deferred to a Limitations section. NGVLA 67's
abstract runs the same shape at 8 sentences with a disclosed correction step (see
`exemplars.md`).

## Equations

Pattern: lead-in ending "is," "is given by," "can be written," or a bare colon → the
display → a lowercase "where.../here..." sentence defining new symbols → a
limit-behavior sentence, an "i.e." restatement, or a flat attribution. Not every
equation gets all of this: NGVLA 43 moves from Eq. 4 straight into "Another case of
interest is that where one wishes to make a map..." with no where-sentence at all.

1. **Lead-in + where-gloss** (GBT 282): "The effect of gain fluctuations on receiver
   sensitivity can be written (see, for instance, Dicke 1946; Kraus 1986; Jarosik 2003;
   or Bersanelli 2010) as: [Eq. 1] here τ is the integration time, f = 1/2τ, and ∆ν is
   the RF detection bandwidth of the measurement."
2. **Survey-then-commit into an equation** (NGVLA 43): "In this memo, we adopt k = 0.5
   unless otherwise stated, yielding [Eq. 1] θLAS = (1/2)(λ/Bmin)." — the equation is the
   payoff of the convention just adopted, not introduced cold.
3. **Flat attribution close** (imfiterrs, verified 3 occurrences): "This is equation 20
   of C97." / "This is equation 21 of C97." / "This is Eq.41 of C97." [sic, no space] —
   no elaboration; the attribution is the whole sentence, every time.

Symbols are defined at first use in running prose, not in a table — the one exception is
NAASC 113's Table 2, "Notation"; NGVLA 67 and NGVLA 43, comparably equation-heavy, still
define everything inline.

## Captions

Verbatim, chosen to complement rather than repeat `exemplars.md`'s caption bank:

1. "Figure 4: Recovered Short Baseline Array images. Top left: SBA alone; Top right:
   SBA+TP (feathered); Bottom left: SBA with TP starting model for CLEAN; Bottom right:
   SBA with TP start model, and TP feathered in afterwards. Black contours represent 20%,
   40%, 60%, and 80% of the input model peak intensity (smoothed by the restoring
   beam)." (NGVLA 67) — panel enumeration by position, then a reading instruction.
2. "Figure 1: A comparison of the mapping speeds of major mm and submm instruments.
   Modified blackbody curves are chosen to be characteristic of star-forming galaxies,
   assuming β = 1.35, T = 58 K (Yun & Carilli, 2002)." (GBT 251) — full sentences and an
   inline citation for the assumed SED.
3. "Table 1: Fidelity metrics evaluated for an SBA dirty image of a point source and an
   auto-cleaned SBA image of a point source. c is the Pearson correlation coefficient and
   the image fidelities F1, F2, F2b and F3 are as defined in Eq. 4-10." (NGVLA 67) —
   defines symbols inline in the caption rather than referring the reader elsewhere.
4. "Table 1: Ratio of integration times for Low-Resolution complements to different
   higher-resolution capabilities." (NGVLA 43, ~line 287) — a noun-phrase caption, no
   verb at all. Captions in this corpus are mostly full sentences, not always — this is
   the counterexample.

Caption length scales with how much interpretation a panel actually needs, from this
noun phrase to an embedded erratum (see `exemplars.md`).

## Citations and references

- **In-text:** author-year, "&" for two/three authors, "et al." beyond, multiple
  citations to one point semicolon-separated in one parenthesis: "(Taylor, Carilli &
  Perley 1999; Thompson, Moran & Swenson 2001)"; "(see, for instance, Dicke 1946; Kraus
  1986; Jarosik 2003; or Bersanelli 2010)" — note "or" before the last item.
- **Memo-number-inline habit:** the memo number is load-bearing, stated in the sentence,
  not left to the reference list: "Carilli et al. (2020, ngVLA memo 82) present a
  modestly improved version..."; "This analysis is similar to that performed for the
  NGVLA Cygnus-A simulation in ngVLA memo 85 (Rosero et al. 2020)." [NGVLA 67]
- **Working abbreviations ("hereafter X"):** "Condon (1997, hereafter C97)" → reused as
  "This is equation 20 of C97," "Eq.41 of C97"; "Mason & Brogan (2013, hereafter MB13)" →
  reused twice more, bare, without re-citing the year.
- **Ticket IDs**, bare in running text, never routed through the reference list: "As
  reported by several users in CASA tickets (CAS-3476, CAS-5879; see also the parent
  ticket CAS-6124)."
- **Bare URLs** with a lead-in sentence, sometimes a contact line right after: "...can be
  found at https://github.com/teuben/dc2019/tree/master/scripts/ngVlaSbaSims [...] Please
  contact me (at NRAO email "bmason") to report any issues." (NGVLA 67). **Private
  communication** likewise cited inline, never in the reference list: "(D. Hughes,
  private communication)" (GBT 251).
- **Two-tier grey-literature bracket** (GBT 251, Appendix A only): peer-reviewed sources
  go in the numbered References; web pages, pamphlets, and talks are bracketed in the
  Appendix instead: "[LMT Bolocam Summary web page]"; "[Devlin et al., astro-ph/00123271]"
  [sic — the source's own arXiv ID, not a transcription error].
- **Reference-list entries, quoted verbatim:** `Dicke, R.H. 1946, Rev.Sci.Instr. 17, 268`
  (GBT 282 — bare journal citation); `Mason, B. et al. 2018, ngVLA memo 43: “The ngVLA
  Short Baseline Array”` (NGVLA 67 — memo cited with a quoted title, like a paper).
- No numbered bracket citations ([1], [2]) and no DOIs anywhere in the corpus.

## Version history and acknowledgements

**Version history** (NGVLA 67, front matter, verbatim, with an uncorrected typo `[sic]`):
```
v1 Oct 9, 2019: first released version.
v2 Jan 8, 2021: run correct joint SBA+core imaging and add appendix explaining how to do
so. Add aperture flux analysis, LAS analysis (disk simulations), and rev.C/revC.01
comparison. Reorganize results section for clarity.
v3 Jun 24, 2021: add clarifying footnote about time ratios
v3b Nov 2021: move uvmodelfit explenation to the section where it belongs   [sic]
```
The other analysis memos vary the format (a shorter block, or a "Revision History"
appendix) but keep the content: a date and a one-line summary of what changed and why.
GBT 282/251 use a two-line minimal stamp instead — see the genre table.

**Acknowledgements** (GBT 251, verbatim, the whole paragraph): "Acknowledgements: Much of
the material in § 3 is based on an early draft science case for GBT Bolometer Arrays
written by Goran Sandell. The author thanks Bill Cotton, Don Wells, and Fred Schwab for
many discussions about array imaging and observing strategies." — short, names
individuals and their specific contribution, no generic "thanks to all" padding. The
corpus's one instance of third-person "the author" is here, in the acknowledgements
convention — not a license to use it in body prose, which never happens.

## LaTeX conventions

Checked against `memo/main.tex` (current draft, first 80 lines): `\documentclass[11pt]
{article}`, `\usepackage[margin=1in]{geometry}`, `amsmath`, `booktabs`, `hyperref` with
`colorlinks=true` (blue link/url color), and `\setlength{\emergencystretch}{2em}` are
all confirmed present exactly as listed. Two custom macros are defined but neither is
invoked anywhere in the draft's 153 lines: `\newcommand{\ngvla}{ngVLA}` (the text still
spells "ngVLA" out literally) and `\newcommand{\arcsec}{^{\prime\prime}}` (no quantity
needing it yet) — treat both as conventions to use going forward, not evidence of
current usage. `---` for the em-dash aside (`cost--- thereby ultimately freeing
resources`, `path--- for prototyping...implementation--- to retiring`) is confirmed: no
space before the dash, one space after. Also confirmed: `\begin{enumerate}` for in-prose
numbered lists; `\author{Brian Mason, Michael Stroh}`, `\date{21 August 2026}`, no
institutional letterhead beyond `\maketitle`; and a real
`\begin{abstract}...\end{abstract}` environment, consistent with every analysis/design
and science-case memo having a labeled Abstract. What plain text cannot establish: the
PDFs' use of bold or italics — the `.txt` corpus strips all character-level formatting,
so no claim about emphasis is verifiable from it without reading the PDFs directly.
