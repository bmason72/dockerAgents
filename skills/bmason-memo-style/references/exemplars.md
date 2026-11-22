# Exemplars: a verbatim bank by function

Every sentence below is verified verbatim against `/workspace/myWriting/txt/*.txt` (allowing
for pdftotext line-break rejoining; arcsecond double-primes fixed from mangled forms like
"17″.3"→"1700 .3"; genuine author typos kept and marked `[sic]`). Source memo in brackets:
ngvlatp, imfiterrs, GBT 282, NGVLA 43, NGVLA 67, NAASC 113, GBT 251. Use this file to answer
"how does he do X" — look up the function, read the four to eight sentences, match the move,
not the words.

## Opening a memo

- "The goal of this memo is to estimate the integration times that would be required to
  match the surface brightness sensitivity of two representative NGVLA configurations with
  single dish (total power) measurements that use a representative variety of antenna
  diameters." [ngvlatp]
- "The CASA task IMFIT fits elliptical Gaussians to image data." [imfiterrs]
- "I have analyzed the past three semesters of archival GBT data and quantified the limiting
  sensitivity of the GBT receivers for continuum measurements using the DCR backend."
  [GBT 282]
- "We present the reference design for an ngVLA Short Baseline Array (SBA) comprising 19 6m
  antennas and 4 18m total power antennas." [NGVLA 43]
- "I have quantified the imaging performance of the ngVLA core, the Short Baseline Array
  (SBA), and the two used jointly together for use cases involving imaging spatially
  extended science targets." [NGVLA 67]
- "We derive some basic considerations relating combining synthesis observations made with
  different arrays, and their relation to single dish imaging." [NAASC 113]
- "We examine the science which can be done with bolometer arrays on the GBT, considering
  both the Penn Array (a 3mm, 64 pixel bolometer array current under construction at the
  University of Pennsylvania) and a notional 6400 pixel array." [GBT 251]

**Shared move:** sentence one is the goal, the object, or a hard number — never a claim
about the field's importance, never "In this memo we present."

## Opening a section

- "The ngVLA reference design (NGVLA Memo 17) calls for 214 antennas, each with a diameter
  of 18 meters." [NGVLA 43, §1]
- "The largest spatial scale that an interferometer can measure is determined by its
  shortest baseline, and it is often said that an interferometer is sensitive to sky
  brightness components of size up to λ/Bmin." [NGVLA 43, §2]
- "It is crucially important for a telescope to be able to form accurate images of the sky
  brightness, with minimal (or known and well-understood) deviations." [NGVLA 67, §4]
- "Deconvolving spatially extended structures is challenging, and the accuracy of the
  resulting images is often limited by the systematic errors and uncertainties inherent to
  the CLEAN process itself." [NGVLA 67, §5.2]
- "The sensitivity of wide bandwidth radio continuum measurements are usually limited by
  receiver gain fluctuations unless the receivers are specially designed." [GBT 282, §1]
- "Bolometer receivers on large-aperture telescopes will quickly integrate down to very
  faint flux densities and we are led to consider confusion." [GBT 251, §2.3]
- "Key assumptions made at the outset are:" [imfiterrs, §1]

**Shared move:** the section's first sentence restates the problem the section solves, in
plain declarative or general-orienting register — never "In this section we will..."

## Stating a goal

- "The goal of this memo is to estimate the integration times that would be required to
  match the surface brightness sensitivity of two representative NGVLA configurations..."
  [ngvlatp]
- "The purpose of this memo is to review the scientific justification for these instruments
  and assess their likely scientific impact." [GBT 251]
- "In order to better quantify the effects of both missing and spurious structure I propose
  an alternate definition of image fidelity, F3, defined as..." [NGVLA 67]
- "In this note I attempt to specify a satisfactory solution for these issues." [imfiterrs]
- "We use an extension of the formalism presented in Mason & Brogan (2013, hereafter MB13)
  to evaluate the sensitivities of the various capabilities under consideration— ngVLA 18m
  array, SBA interferometer, total power antennas— and to calculate relative integration
  time requirements." [NGVLA 43]

**Shared move:** the goal is named once, plainly, usually as the first or second sentence
of the memo or the section that establishes the method — never re-announced later.

## Defining a quantity or symbol

- "Nb,eff is the number of un-taper-reweighted baselines that would be needed to provide
  identical Jy/bm sensitivity." [ngvlatp]
- "here τ is the integration time, f = 1/2τ, and ∆ν is the RF detection bandwidth of the
  measurement." [GBT 282]
- "where D represents the diameter of the interferometer or single dish antennas, and
  Nb,eff(θint) represents the effective number of interferometer baselines as a function of
  uv-taper, given by Eqs. 9 and 15 in Appendix C." [NGVLA 43]
- "where βi = Max(|Ii|, |Mi|)." [NGVLA 67]
- "Defining the true sky brightness M (the input model to the simulation) and the synthesis
  image formed as I, one 'classical' definition of image fidelity is:" [NGVLA 67]
- "Symbols used in this note are as follows: ρ = overall signal to noise ratio of the
  Gaussian (defined below); A = normalization of the Gaussian component in question; I is
  the integrated flux density of the Gaussian component..." [imfiterrs]

**Shared move:** the symbol is glossed in the same sentence as the equation, or the
sentence immediately after it — never deferred to a separate table unless the memo is
unusually equation-dense (NAASC 113's Table 2 is the one exception).

## Adopting a convention after surveying alternatives

- "No clear consensus exists in the literature as to how a Largest Angular Scale (LAS)
  θLAS is to be defined, and indeed it dependens [sic] on the signal-to-noise ratio,
  uv-coverage and sky image characteristics in question." [NGVLA 43]
- "Using the parameterization θLAS = kλ/Bmin, the VLA adopts values of either k = 0.6 or
  k = 0.8, depending on the configuration. ALMA adopts k = 0.6..." [NGVLA 43]
- "Wilner & Welch (1994) tabulate the values of k for which observations of a Gaussian
  component of FWHM kλ/Bmin on a baseline of length Bmin recover 50% (k = 0.44), 1/e ∼ 37%
  (k = 0.54), and 10% (k = 0.80) of the total flux." [NGVLA 43]
- "In this memo, we adopt k = 0.5 unless otherwise stated, yielding" [NGVLA 43]
- "An alternative approach in this case could be to match the signal-to-noise ratio (SNR)."
  [NAASC 113]
- "Adopting the least stringent of the criteria, we find required 7m-array integration
  times of 1.3 (configuration 4) to 6.3 times (configuration 1, most compact) the 12m-array
  integration time." [NAASC 113]

**Shared move:** name every competing convention with its source and its number, then
commit to one in a single plain sentence — never present only the chosen convention.

## Introducing an equation

- "The effect of gain fluctuations on receiver sensitivity can be written (see, for
  instance, Dicke 1946; Kraus 1986; Jarosik 2003; or Bersanelli 2010) as:" [GBT 282]
- "Blain et al. (2002) estimate the 3mm source counts to be" [GBT 251]
- "It can be shown that the limiting flux densities (S1, S2) for two telescopes with
  different beam sizes (Ω1, Ω2) have the ratio" [GBT 251]
- "In this memo, we adopt k = 0.5 unless otherwise stated, yielding" [NGVLA 43]
- "one 'classical' definition of image fidelity is:" [NGVLA 67]

**Shared move:** a short clause ending "is," "is given by," "can be written," "is then," or
a bare colon — the display equation is a grammatical continuation of the sentence, never
introduced cold with "Equation 1 below shows..."

## Following an equation

- "This metric has a maximum value of 1.0, corresponding to perfect fidelity, but is
  unbounded from below." [NGVLA 67]
- "This metric goes to infinity for a perfect image; unity when the Mi are >> Ii; and zero
  when the Ii are >> Mi." [NGVLA 67]
- "i.e., the image fidelity is taken to be the maximum deviation between the true sky and
  our (telescope-data based) model of it, divided by the peak true sky brightness."
  [NGVLA 67]
- "This is equation 20 of C97." [imfiterrs]
- "This assumes that λ < 2." [GBT 251]
- "for an ideal (gain-fluctuation free) system this will have a value of unity." [GBT 282]

**Shared move:** either a limit-behavior sentence, an "i.e." plain-English restatement, or a
flat attribution — never leave an equation to speak for itself.

## Launching a worked example

- "First consider a survey of a nearby star-forming core." [GBT 251]
- "As a second example, consider a blind, large-area Galactic plane survey." [GBT 251]
- "We consider the maximal case of a 12′ × 12′ FOV, for which the instantaneous coverage is
  0.04 deg2." [GBT 251] — declarative, not the bare imperative; included here because it
  still launches straight into the numbers of the specific case, not because it uses
  "Consider..."
- "As a starting point we calculate..." [ngvlatp]
- "As a sanity check, we can see what we predict the 7m-array integration time should be to
  get a good..." [NAASC 113]

**Shared move:** "Consider..." or "As a starting point..." launches, with no further
scene-setting, straight into the numbers of the specific case; GBT 251 also does this with
the declarative "We consider..." — the imperative isn't required, only the immediate drop
into the specific case.

## Reporting a result with a number

- "This resulted in the simulated single dish image recovering only 56% of total flux of
  the input image." [NGVLA 67]
- "In one half-hour the Penn Array on the GBT should achieve an RMS of 50 µJy on a 5′ × 5′
  field." [GBT 251]
- "The Penn Array will be able to image this region to 0.1 mJy RMS in ∼ 2 hrs, hundreds of
  times faster than IRAM." [GBT 251]
- "the SBA interferometer matches the sensitivity of the ngVLA SWcore configuration in
  2.78× the integration time; the four SBA total power dishes match the SBA interferometer
  in 7.08/4 = 1.77× the SBA integration time, or 1.77 × 2.78 = 4.92× the ngVLA SWcore
  integration time." [NGVLA 43]
- "I find typical fractional gain fluctuations of ∆G/G ∼ 5 × 10−4 at 5 Hz." [GBT 282]
- "In all there were 26,503 good records in the analysis." [GBT 282]

**Shared move:** the number carries the sentence; the intermediate arithmetic (7.08/4 =
1.77×) is shown in prose rather than left for the reader to redo from a table.

## Comparing two instruments or approaches

- "Wilner & Welch (1994) point out that a baseline of length Bmin will only measure 3% of
  the total flux density of a Gaussian component of FWHM λ/Bmin." [NGVLA 43]
- "When ALMA is fully operational it will exceed this by a factor of about three."
  [GBT 251]
- "These authors mosaiced a 5′.5 × 5′.5 region in Serpens to an RMS of 0.9 mJy/beam with a
  beam FWHM of 5″. This required well over 50 hours of integration time." [GBT 251]
- "So indeed the factor of four in integration time per pointing between 7m and 12m arrays
  is about right for these observations." [NAASC 113]
- "The instantaneous uv coverage of the SBA and ngVLA SWcore is shown in Fig. 3." [NGVLA 43]
- "Feathering provides more accurate total power information than just using the total
  power data to initialize the interferometric clean model, although the latter is better
  than not using any total power information at all." [NGVLA 67]

**Shared move:** the comparison ends in a ratio or a time ("X times faster than Y," "N
hours vs. M minutes"), never an adjective like "much better."

## Sanity-checking

- "This expression gives a synthesized beam of 0.9″ for a 200kλ (FWHM) taper, consistent
  with standard rules of thumb." [ngvlatp]
- "This heuristic provides a useful check on the numerics since in the limit that the taper
  is broader than the longest baselines Nb,eff should revert to the physical number of
  baselines (which is the case for the calculations we present)." [ngvlatp]
- "As a sanity check, we can see what we predict the 7m-array integration time should be to
  get a good..." [NAASC 113]
- "The Gaussian fit was performed two different ways: first, with au.fitFITSbeam, and
  second, with completely independent code in IDL; results agreed to within 0″.01."
  [NGVLA 67]
- "A comparable image fidelity ∼ 0.6 (with no noise corrupting the simulation) is
  obtained." [NGVLA 67]

**Shared move:** validate a derived number against an independent method, a limiting case,
or a familiar rule of thumb, and say explicitly that it checks out.

## Stating an assumption or a neglected effect

- "Assume equal efficiencies, system temperatures etc." [ngvlatp]
- "The single-dish map will often require a "guard band" of blank sky around the region of
  interest; we neglect this edge effect as a use-case dependent overhead, which is smaller
  for larger mosaics." [ngvlatp]
- "None of the simulations included thermal noise or other systematic corruptions (e.g.
  tropospheric phase noise or antenna pointing errors)." [NGVLA 67]
- "All simulations were run with zero sky opacity." [NGVLA 67]
- "We neglect the effects of the reimaging optics (lyot stop, lenses, etc), which needs
  further investigation." [GBT 251]
- "Here we are assuming that instrumental parameters such as Tsys and aperture efficiencies
  are equal." [NGVLA 43]

**Shared move:** state the omission as a flat declarative, often in the same sentence as
the derivation it simplifies — no apology, sometimes an immediate quantified consequence.

## Caveating

- "Results for S-band and the prime focus receivers are inconclusive; RFI may be a
  factor." [GBT 282]
- "The single dish integration times do not include an allowance for frequency or position
  switching, which would further increase the required single dish integration times."
  [NAASC 113]
- "The RevC.01 configuration could be expected to produce improved fidelity... but these
  considerations were not within the scope of this investigation." [NGVLA 67]
- "The optimal choice is likely use-case dependent in ways that can only be addressed by
  detailed simulations." [NGVLA 43]
- "More, smaller antennas would be scientifically desirable in order to sample shorter
  spacings and provide more uv coverage; the fundamental constraint is cost." [NGVLA 43]
- "Given the demand for GBT 3mm time, and real-world uncertainties such as the value of
  σ8, this is probably not a winning application." [GBT 251]

**Shared move:** the caveat sits inside the same sentence or paragraph as the claim, and
usually resolves into a mitigation, a named future test, or a blunt "not this time" verdict
— never a separate Limitations section (imfiterrs, a requirements spec, is the one
exception).

## Admitting a failure or error

- "I also attempted an independent measurement of LAS using uvmodelfit but encountered
  various problems." [NGVLA 67]
- "The appropriate time ratio to use for the Rev.C configurations in question is 1.03; the
  value used here was erroneously carried forward from a previous simulation." [NGVLA 67]
- "In the process of repeating this analysis I identified a mistake in the SDmod procedure
  in analysis presented in v1" [NGVLA 67]
- "Erratum: Jim Condon has pointed out that the rms for point source detection in table 1
  and elsewhere in this memo should be sqrt(2) higher than it is — I used beam volume
  instead of variance beam volume (24jun03)." [GBT 251]
- "This bias is occuring [sic] in the sdimaging step." [NGVLA 67]
- "The basis of the error in the normalization is not clear, and the errors are clearly too
  large in some cases." [imfiterrs]

**Shared move:** the error is named, dated where relevant, and often quantified (sqrt(2)
higher, 1.03 vs. the value used) — never softened into "there may have been some
imprecision."

## Hedging a recommendation

- "This is probably a reasonable approximation for the SBA reference design, which shares a
  site and many design elements." [NGVLA 43]
- "It is likely that a factor of a few increase in the number of pixels will be obtainable
  at a fairly modest cost." [GBT 251]
- "Based on a quantitative evaluation, I recommend and use an improved fidelity metric F3.
  For high-fidelity reconstructions, F3 and the original ngVLA fidelity metric (F2b) give
  very similar results for the main use cases I examined, though they differ for
  low-fidelity images. F2 and F1 are less well-behaved." [NGVLA 67]
- "Best practices suggest that the optimal approach to imaging multi-array data is to
  perform the deconvolution jointly, i.e., including all of the interferometric data in a
  single deconvolution." [NGVLA 67]
- "They can be mitigated somewhat by longer observations, which increases the
  uv-coverage." [NGVLA 43]

**Shared move:** the recommendation is stated, then immediately scoped by "probably,"
"likely," or a named condition under which it holds — and, when a tool comparison is
involved, an honest ranking of the losers ("F2 and F1 are less well-behaved") rather than
silence about them.

## Wry or understated verdicts

- "So indeed the factor of four in integration time per pointing between 7m and 12m arrays
  is about right for these observations." [NAASC 113]
- "Precisely how to count these "comparable" baselines is somewhat a matter of taste–
  similar to asking: what is the exactly optimal array configuration?" [NAASC 113]
- "This turns out not to matter much, because:" [NAASC 113]
- "It turns out that small, wide-field optical telescopes are much more efficient for this
  purpose." [GBT 251]
- "Tuned automasking gives the best results, though this is a question of the lesser of
  three evils." [NGVLA 67]
- "This is fundamentally a point source observation so the Penn Array delivers most
  of the science and no large array is needed." [GBT 251]

**Shared move:** the verdict undercuts or plainly states an outcome without any
self-congratulation — "about right," "turns out," "the lesser of three evils" — never a
laudatory adjective about his own result.

## Cross-referencing figures and tables

- "The instantaneous uv coverage of the SBA and ngVLA SWcore is shown in Fig. 3."
  [NGVLA 43]
- "The joint SBA+core images are a dramatic improvement on the ngVLA core-only images, and
  successfully reproduce higher-resolution structures that cannot be seen in the SBA
  images; see Figure 7." [NGVLA 67]
- "Figures 1 and 2 compare the sensitivity of the GBT/Penn Array combination to a selection
  of other instruments for extragalactic and galactic targets respectively." [GBT 251]
- "Sensitivities for three other cases of Penn Array observing... are shown in Table 1."
  [GBT 251]
- "The properties of the data are summarized in Table 1." [GBT 282]
- "Note that our preferred metric is F3, the next to last column in the table." [NGVLA 67]

**Shared move:** the figure or table is usually the grammatical subject or object of an
active verb ("is shown in," "compare," "summarized in") rather than a parenthetical
afterthought — though "(see Fig. N)" and "; see Figure N" both occur and should be varied
in, not banned.

## Captions

- "Figure 1: Fraction of flux recovered in a simulated observation of a uniform disk with
  the ngVLA core (snapshot; RevC and RevC.01) and the SBA interferometer (snapshot and 5h
  track)." [NGVLA 67]
- "Table 4: Image fidelity and total flux retrieval results for the range of datasets and
  reconstruction techniques discussed in the text... Note that our preferred metric is F3,
  the next to last column in the table." [NGVLA 67]
- "Figure 4: Prime focus 2." [GBT 282]
- "Figure 7: C-band. The bimodality in the gain distribution comes from differing stability
  in X (less stable) and Y (more stable) polarizations." [GBT 282]
- "Erratum: Jim Condon has pointed out that the rms for point source detection in table 1
  and elsewhere in this memo should be sqrt(2) higher than it is" [GBT 251]

**Shared move:** full self-contained sentences, panels enumerated by position, caption
length scaling with how much interpretation the panel actually needs — from one terse noun
phrase to an embedded erratum.

## Concluding

- "The major conclusions of this work are as follows:" [NGVLA 67]
- "It is essential that any telescope subsystems be reviewed with total power specific
  issues in mind." [NGVLA 43]
- "Nevertheless, for receivers other than the Ka-band receiver, these total power results
  are indicative of the best sensitivity which can be expected in practice with existing
  receiver architectures and optical signal modulation schemes (scanning, nodding
  subreflector nodding) on the GBT." [GBT 282]
- "There is potentially a very great payoff from large bolometer arrays on the GBT. However
  there are many challenges which must be overcome." [GBT 251]
- "Finally, it's worth noting that while this is a continuum only simulation— important
  elements of the scripts probably won't work for cubes— it is in practical terms most
  indicative of one channel of a spectral line use case..." [NGVLA 67]
- "Here again, a detailed numerical application of their results to the observing cases we
  consider here would be useful." [NAASC 113]

**Shared move:** the last substantive sentence is a hedged practical point or a named next
test, never "In conclusion" or a restated abstract.

## Acknowledging

- "Acknowledgements: Much of the material in § 3 is based on an early draft science case
  for GBT Bolometer Arrays written by Goran Sandell." [GBT 251]
- "The author thanks Bill Cotton, Don Wells, and Fred Schwab for many discussions about
  array imaging and observing strategies." [GBT 251]
- "Please contact me (at NRAO email "bmason") to report any issues." [NGVLA 67]

**Shared move:** short, names individuals and what they specifically contributed, no
generic "thanks to all who made this possible."

---

## Three full paragraphs, with anatomy

### 1. Procedures/results (NGVLA 67, §5.1)

> "I found that high-fidelity simulation and imaging of total power data for this use case
> required care and some special procedures. My initial attempt at simulating total power
> observations of 30 Dor straightforwardly comprised running simobserve with appropriate
> values (e.g. D = 18m and the 30 Dor model already shown) and gridding the total power
> "MS" into an image following the guidance in the M100 CASAguide. Specifically, a SF
> gridding function was used with a support region of N = 7 and 9 pixels per primary beam.
> Results were evaluated in comparison to the model imaged smoothed by a Gaussian with a
> width as specified in the total power image header. This resulted in the simulated
> single dish image recovering only 56% of total flux of the input image. A comparable
> image fidelity ∼ 0.6 (with no noise corrupting the simulation) is obtained. The peak flux
> density per beam is also only 65% of what is obtained by smoothing the input model
> smoothed with the 47″.7 (FWHM) Gaussian beam given in the image header."

Anatomy: S1 is the topic sentence — the finding, stated before any method detail ("required
care and some special procedures"). S2 narrates the actual chronological attempt in first
person, flagged as an "initial attempt" (implying revision to follow, without saying so
yet). S3-S4 are plain procedural detail, no hedging. S5 delivers the number that shows the
first attempt under-delivered (56%, not the 90%+ he wants). S6 is an inline sanity check —
an independent expectation (∼0.6, with noise switched off) that confirms 56% isn't an
absurd number, just a real deficit. S7 adds a second, related number (65%) that sets up the
diagnostic paragraph that follows it in the memo.

### 2. Worked example with "Consider" (GBT 251, §3.1)

> "First consider a survey of a nearby star-forming core. Such a survey has been done by
> Testi & Sargent (1998) at 3mm with the OVRO array. These authors mosaiced a 5′.5 × 5′.5
> region in Serpens to an RMS of 0.9 mJy/beam with a beam FWHM of 5″. This required well
> over 50 hours of integration time. In one half-hour the Penn Array on the GBT should
> achieve an RMS of 50 µJy on a 5′ × 5′ field."

Anatomy: S1 launches with the bare imperative "consider," no subject, no scene-setting. S2
grounds the example in a real, cited precedent rather than a hypothetical. S3 gives the
precedent's own numbers precisely (area, RMS, beam) — these are not rounded for effect. S4
states the precedent's cost in plain terms (50 hours), which is the number the whole
example exists to beat. S5 closes with his own instrument's number on a directly comparable
field and time, leaving the reader to do the division (half an hour vs. fifty-plus hours)
rather than stating the ratio explicitly — the comparison lands harder for being unstated.

### 3. Survey-then-commit (NGVLA 43, §2)

> "The largest spatial scale that an interferometer can measure is determined by its
> shortest baseline, and it is often said that an interferometer is sensitive to sky
> brightness components of size up to λ/Bmin. It is typically the case, however, that
> practical performance at these largest scales is not very good. For instance, Wilner &
> Welch (1994) point out that a baseline of length Bmin will only measure 3% of the total
> flux density of a Gaussian component of FWHM λ/Bmin. No clear consensus exists in the
> literature as to how a Largest Angular Scale (LAS) θLAS is to be defined, and indeed it
> dependens [sic] on the signal-to-noise ratio, uv-coverage and sky image characteristics
> in question. Using the parameterization θLAS = kλ/Bmin, the VLA adopts values of either
> k = 0.6 or k = 0.8, depending on the configuration. ALMA adopts k = 0.6, which is the
> largest uniform disk for which simulated observations using ALMA configurations recover
> 10% of the total flux density. Wilner & Welch (1994) tabulate the values of k for which
> observations of a Gaussian component of FWHM kλ/Bmin on a baseline of length Bmin recover
> 50% (k = 0.44), 1/e ∼ 37% (k = 0.54), and 10% (k = 0.80) of the total flux. In this memo,
> we adopt k = 0.5 unless otherwise stated, yielding θLAS = (1/2)(λ/Bmin). For the
> nudged-30m-SWcore.cfg ngVLA configuration the shortest baseline is 30.3 m, corresponding
> to an LAS by this definition θLAS = 10″.2 at 3mm."

Anatomy: S1 is a general textbook fact, the section's opener. S2's "however" is the pivot
that justifies the rest of the paragraph existing at all. S3 backs the pivot with a cited
number (3%) rather than leaving "not very good" unsupported. S4 names the actual free
parameter (k) and states plainly that the field has no consensus — this is the moment a
generic writer would just assert a value instead. S5-S7 are the survey proper: three named
conventions (VLA, ALMA, Wilner & Welch), each with its own number attached, none dismissed.
S8 is the commit, a single plain declarative sentence with no further justification needed
because the survey already did the justifying — and it flows straight into the equation.
S9 is the payoff: the just-adopted convention immediately produces a concrete number for
his own configuration, closing the loop between abstraction and hardware.
