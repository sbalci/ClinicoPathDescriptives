# ClinicoPathDescriptives 1.2.0 release review

> **Historical baseline.** The [24 December repair and retest](../release-review-2026-12-24/README.md) supersedes this decision. All 199 independent checks now pass on the clean build. The findings below describe the previous code.

**Hold the jamovi library submission.** Two analyses can silently square frequencies. In a third, moving the same two columns can reverse the result of a missingness test. A variable name can change which observations are flagged, and a clinical report can contradict its own warnings. These issues remain in the analysis code.

23 December 2026 • macOS arm64 • jamovi 28.19.0 • R 4.6.0 • jmvcore 2.7.38 • jmvtools 28.4

Sibling baseline `2855b62` • ClinicoPath umbrella `2e1f3f018` • 14 production analyses in Exploration

## Decision and scope

I reviewed the sibling module, compared its analysis files with the umbrella and exercised an isolated installation. The update covers user documentation, the Data Library catalog, translations, and the nine existing workbooks. The numerical methods, thresholds, defaults, menu routing and analysis sources are unchanged.

The installed sibling passed **172 of 199 independent checks**. Several of the 27 discrepancies arise from the same cause. These are selected synthetic examples, so the fraction passing is not an estimate of accuracy in clinical data. A separate inspection found unsafe record-merging advice and inconsistent blank handling.

| Analysis | Options | Results | Checks passed | Assessment | Main issue or tested behavior |
|---|---:|---:|---:|---|---|
| Age Pyramid | 25 | 7 | 13/14 | Needs work | Stale results after invalid breaks in R |
| Alluvial Diagrams | 22 | 4 | 11/13 | Hold | Double counting |
| Benford Analysis | 2 | 10 | 25/26 | Needs work | Eligibility at exactly 100-fold range |
| Categorize Continuous Variables | 18 | 8 | 13/13 | Passed sampled checks | Cut points, ties and denominators |
| Single Variable Quality Check | 13 | 12 | 7/12 | Hold | Units and contradictory reassurance |
| Chi-Square Post-Hoc Tests | 21 | 18 | 21/24 | Hold | Double counting, retained note and precision |
| Cross Tables | 9 | 11 | 13/14 | Needs work | Ambiguous missing row |
| Multi-Variable Visual Quality | 11 | 10 | 9/10 | Hold | MCAR depends on column order, unsafe deduplication advice |
| Outlier Detection | 18 | 10 | 7/10 | Hold | Lost flags and unsupported subsample claim |
| Summary of Categorical Variables | 1 | 8 | 8/9 | Needs work | Completeness in weighted reports |
| Summary of Continuous Variables | 6 | 9 | 9/12 | Needs work | Loss of precision with large offsets |
| Table One | 7 | 9 | 9/10 | Needs work | Expanded versus source counts |
| Variable Tree | 33 | 5 | 10/13 | Needs work | Empty labels and claims about hidden branches |
| Venn Diagram | 48 | 14 | 17/19 | Hold | Missingness changes with the chosen positive level |

Counts use the analysis YAML options excluding Data and top-level result items. Six analyses have high-priority findings, seven others need corrections and one passed the selected checks. All 14 have implementations. No missing, orphaned or placeholder analyses were identified.

## Findings by analysis

### Age Pyramid

**Medium.** On an initialized R6 instance, custom breaks outside the valid range left nine previous population rows, six data-summary rows, two plot states and two text results after rejection. A subsequent valid run matched a clean run. Clear all outputs before rejecting invalid breaks and repeat this transition in jamovi, where the host can invalidate results separately. See [R/agepyramid.b.R:81](../../R/agepyramid.b.R#L81) and [R/agepyramid.b.R:1227](../../R/agepyramid.b.R#L1227). Fractional weights, band endpoints, empty bands, weighted quartiles and percentage denominators agreed with direct tabulation.

### Alluvial Diagrams

**High.** Three paths with frequencies 1, 2 and 3 became 1, 4 and 9 when the same field was used for dataset weights and the GG Alluvial weight. The largest share rose from 50% to 64.3%. The condensation measure used six expanded rows in place of three source rows. Automatic expansion in [R/alluvial.h.R:372](../../R/alluvial.h.R#L372) precedes aggregation at [R/alluvial.b.R:1045](../../R/alluvial.b.R#L1045) and [R/alluvial.b.R:1233](../../R/alluvial.b.R#L1233). The text at [R/alluvial.b.R:1423](../../R/alluvial.b.R#L1423) and [R/alluvial.b.R:1689](../../R/alluvial.b.R#L1689) also needs a consistent denominator. Prevent the two weight sources from being applied together. Single-source flow totals and percentages agreed.

### Benford Analysis

**Medium.** With `6 * 10^seq(0, 2, length.out = 500)`, the endpoints 6 and 600 span exactly two decades. The calculation reports 1.99 and withholds the assessment. Equivalent ranges starting at 1 or 100 pass. Handle floating-point equality at the existing range threshold in [R/benford.b.R:132](../../R/benford.b.R#L132), [R/benford.b.R:152](../../R/benford.b.R#L152), [R/benford.b.R:448](../../R/benford.b.R#L448) and [R/benford.b.R:598](../../R/benford.b.R#L598). Prefix counts, expected shares, Pearson statistics, mean absolute deviations, the circular moment and the sparse-bin checks passed for the other examples.

### Categorize Continuous Variables

The sampled manual boundaries and exclusions, means and standard deviations, type-7 quantiles, equal intervals, median split and an exhaustive three-class within-group sum-of-squares comparison agreed. In the saved example, four quantile bins contain 54, 51, 55 and 40 observations. Keeping identical ages together helps explain the unequal sizes. The cut points have no established clinical meaning.

### Single Variable Quality Check

1. **High.** Ages of 125–160 hours trigger a warning for age over 120 years. Heights labeled `meters` and `m` produce different results. Creatinine at 11–15 mg/L is flagged while 1.1–1.5 mg/dL passes. The reverse occurs for 125–160 mg/L and 12.5–16 mg/dL. This can change the grade by five points. Normalize supported units and withhold comparisons with a reason for unsupported units. See [R/checkdata.b.R:367](../../R/checkdata.b.R#L367), [R/checkdata.b.R:1055](../../R/checkdata.b.R#L1055), [R/checkdata.b.R:1084](../../R/checkdata.b.R#L1084) and [R/checkdata.b.R:1118](../../R/checkdata.b.R#L1118).
2. **High.** For ages 121–150 the report acknowledges one failed plausibility check and then states that no check detected any issue. Gate the all-clear text on actual findings at [R/checkdata.b.R:3357](../../R/checkdata.b.R#L3357).
3. **Interpretation.** With a blank, a space, an actual NA, the text “NA” and two named categories, this analysis counted three missing entries and Multi-Variable Visual Quality counted one. See [R/checkdata.b.R:1937](../../R/checkdata.b.R#L1937) and [R/dataquality.b.R:184](../../R/dataquality.b.R#L184). Define a consistent import and missing-code policy. The difference was demonstrated using an R factor.

### Chi-Square Post-Hoc Tests

1. **High.** Counts of 32, 18, 23 and 27 give N = 100 and Pearson p = 0.07044043 using either frequency input alone. Using the same dataset weights and Counts produces 1,024, 324, 529 and 729, N = 2,606 and p ≈ 1.46 × 10⁻⁶⁹. Reject the conflicting input before expansion. See [R/chisqposttest.h.R:692](../../R/chisqposttest.h.R#L692), [R/chisqposttest.b.R:28](../../R/chisqposttest.b.R#L28) and [R/chisqposttest.b.R:1629](../../R/chisqposttest.b.R#L1629). Test both valid single inputs, the conflict and recovery.
2. **Medium.** Rows (61, 30) and (142, 40) yield p = 0.049972999882. The detailed output rounds this to 0.0500 while calling it significant at 0.05. Apply the decision-aware precision used in the report sentence at [R/chisqposttest.b.R:2091](../../R/chisqposttest.b.R#L2091), [R/chisqposttest.b.R:2128](../../R/chisqposttest.b.R#L2128) and [R/chisqposttest.b.R:2252](../../R/chisqposttest.b.R#L2252).
3. **Medium.** Replacing a 3 × 3 table with homogeneous pairs by a table of all tens left the old homogeneous-pair explanation alongside the new no-tests note in the same R6 instance. Reset the note together with its table at [R/chisqposttest.b.R:2019](../../R/chisqposttest.b.R#L2019) and [R/chisqposttest.b.R:2315](../../R/chisqposttest.b.R#L2315).

Pearson and exact Fisher tests, expected counts, adjusted residuals, effect sizes, the residual plot cutoff, omnibus gating and selected Holm, Bonferroni and Benjamini–Hochberg comparisons matched independent calculations. Bootstrap coverage and Monte Carlo calibration remain unassessed.

### Cross Tables

**Medium.** A category literally named `(Missing)` and actual missing values have identical labels in the clinical table. One row represents 16 of 32 recorded observations and the other eight missing observations. Use a unique label in [R/crosstable.b.R:1681](../../R/crosstable.b.R#L1681). A disabled duplicate information item remains in [jamovi/crosstable.r.yaml:124](../../jamovi/crosstable.r.yaml#L124) and [R/crosstable.b.R:1880](../../R/crosstable.b.R#L1880). The selected group tests, multiplicity adjustments and continuous, binary and multinomial standardized differences agreed.

### Multi-Variable Visual Quality

1. **High.** In the seeded 200 × 33 fixture, moving the two incomplete columns from positions 32–33 to the front changes Little’s test from χ²(64) = 92.03, p = 0.0124 to χ²(64) = 68.04, p = 0.3415. An independent Gaussian EM calculation grouping by complete observation masks gives χ²(64) = 68.039517 and p = 0.341466 in both orders. The 53-variable guard at [R/dataquality.b.R:297](../../R/dataquality.b.R#L297) does not account for the integer range in the installed dependency path at [R/dataquality.b.R:409](../../R/dataquality.b.R#L409). The run emitted an integer-coercion warning. Require representable, distinct masks, otherwise withhold the test and explain why. A high p-value cannot establish that data are missing completely at random.
2. **High.** The recommendations at [R/dataquality.b.R:1770](../../R/dataquality.b.R#L1770) advise merging records for a patient and keeping the most complete or recent record. Repeated visits, lesions and specimens can all be legitimate. Identify the unit of analysis, study key and collection time before deciding whether records duplicate one another. The reviewed examples retain the records.

### Outlier Detection

1. **High.** Renaming a measurement from `marker` to `Row` reduces the number of equal-tailed interval flags from 12 to 6 and highest-density interval flags from 8 to 4. The helper uses `Row` internally. Use distinct internal names, then restore labels and row identities at [R/outlierdetection.b.R:1370](../../R/outlierdetection.b.R#L1370). Check both single and multiple variables.
2. **Medium.** A seeded sample of 100 from 1,050 records gave one standard Z flag at 3.29. Fitting the same rule to all rows yielded none. The center and scale change when refitted, so the sample count cannot be described as a lower bound on the full count. Correct [R/outlierdetection.b.R:2023](../../R/outlierdetection.b.R#L2023), [R/outlierdetection.b.R:2221](../../R/outlierdetection.b.R#L2221) and [jamovi/outlierdetection.a.yaml:248](../../jamovi/outlierdetection.a.yaml#L248). Describe the settings at [jamovi/outlierdetection.a.yaml:143](../../jamovi/outlierdetection.a.yaml#L143) as screening choices and avoid assigning clinical significance to the threshold.

### Summary of Categorical Variables

**Medium.** For A, B, B, NA with weights 1, 0, 0, 0, the positive-weight counts agree. The clinical panel claims no missing values and the draft describes all observed cases as A. Specify the weighted subset and report raw missingness separately at [R/reportcat.b.R:1100](../../R/reportcat.b.R#L1100), [R/reportcat.b.R:1159](../../R/reportcat.b.R#L1159) and [R/reportcat.b.R:1194](../../R/reportcat.b.R#L1194). Valid and total percentages and fractional weight sums passed the other comparisons.

### Summary of Continuous Variables

**Medium, numerical edge.** Adding 10¹⁶ to three repeats of 0, 2, 4, 6 and 8 preserves all input differences. SD nevertheless changes from 2.927700 to 2.814929, skewness from 0 to 0.12 and Pearson kurtosis from 1.70 to 1.83. Shapiro–Wilk changes from p = 0.10279 to p < 0.001. Test translation invariance after stable centering and guard opposite-sign extremes at [R/summarydata.b.R:365](../../R/summarydata.b.R#L365), [R/summarydata.b.R:719](../../R/summarydata.b.R#L719) and [R/summarydata.b.R:890](../../R/summarydata.b.R#L890). Ordinary-scale moments, quartiles, missingness and the Tukey fence comparison agreed.

### Table One

**Low, reporting.** Four rows carrying frequencies 32, 18, 23 and 27 yield the correct frequency total of 100. Text calls this the original dataset and uses the word rows. Label the source and expanded counts separately at [R/tableone.b.R:399](../../R/tableone.b.R#L399), [R/tableone.b.R:1011](../../R/tableone.b.R#L1011) and [R/tableone.b.R:1282](../../R/tableone.b.R#L1282). Available-case, complete-case and frequency-only denominators and ordinary summaries agreed.

### Variable Tree

1. **Medium.** An empty label in the first split leads to an invalid first argument in `exists()` at [R/vartree.b.R:1661](../../R/vartree.b.R#L1661). Use a safe key or supply a recoding notice.
2. **Medium.** After all six combinations are pruned, the report still says all six were displayed. With entirely missing measurements it claims that means and standard deviations were displayed. Count visible combinations and finite summaries at [R/vartree.b.R:903](../../R/vartree.b.R#L903), [R/vartree.b.R:1537](../../R/vartree.b.R#L1537) and [R/vartree.b.R:1915](../../R/vartree.b.R#L1915). Membership denominators and finite median and quartile summaries agreed in the other cases.

### Venn Diagram

**High.** Changing the positive level from `Y` to the literal label `NaN` changes the complete population from four to five. A numeric missing NaN can also become a positive member when that label is explicitly selected in R. Separate missing values from legitimate labels before factor conversion and test positive-level invariance at [R/venn.h.R:1157](../../R/venn.h.R#L1157), [R/venn.b.R:131](../../R/venn.b.R#L131) and [R/venn.b.R:575](../../R/venn.b.R#L575). Ordinary intersections, row identities, exclusive regions, the union and four R plot callbacks passed. The UpSetR path emitted three ggplot2 deprecation warnings.

## What changed for users

- The [guided article](../../vignettes/00-guided-examples.Rmd), [vignette index](../../vignettes/README.md), [README](../../README.md) and [NEWS](../../NEWS.md) describe the saved settings and their limits. The clinical workflow now preserves unknown status and distinguishes observed events from a fixed-time endpoint. The high-versus-low grade comparison changes from p = 0.0482 with Holm to p = 0.0723 with Bonferroni. Both use the same 248 records. The Venn analysis also uses 248, with only 246 records common to both selections.
- All nine original files were edited and saved in the jamovi desktop GUI with an introductory exercise. The number of saved analyses increased from 24 to 27 and distinct functions from 11 to 14. The English teaching notes are embedded in the workbooks. Catalog descriptions and tags were refreshed, with Turkish translations for the descriptions.
- The [catalog source](../gui-examples.yaml) and [registration script](../register-gui-examples.R) preserve the existing paths, titles and other manifest sections. Only the nine translated descriptions were added to the umbrella translation source for later regeneration. The module updater leaves the sibling workbooks in place.

| Workbook | Rows | Analyses | What the user can change or check |
|---|---:|---:|---|
| [Histopathology](../../data/histopathologyDescriptives.omv) | 250 | 9 | Compare denominators, expected counts, residuals and Holm versus Bonferroni in the new chi-square analysis. |
| [Table One](../../data/tableone_test.omv) | 150 | 4 | Compare four layouts and account for 123 complete laboratory records. |
| [Age Pyramid](../../data/agepyramid_test.omv) | 500 | 1 | Change the width of the two age displays. The same 485 records contribute. |
| [Benford](../../data/benford_test.omv) | 500 | 2 | Start with one digit for population and two for PSA. Change only the digit count on the same variable. |
| [Single Variable Quality Check](../../data/checkdata_test.omv) | 200 | 3 | Compare site, age and ALT. Vary the rare-category threshold. |
| [Multi-Variable Visual Quality](../../data/dataquality_test.omv) | 205 | 1 | Compare the 21 complete rows across 27 variables with the subset after deselection. |
| [Categorical summaries](../../data/reportcat_test.omv) | 300 | 1 | Compare 40/120 measured observations with 40/300 total records. |
| [Continuous summaries](../../data/summarydata_test.omv) | 200 | 4 | Change quantile groups for tied ages and compare three methods underlying the 32 composite flags. |
| [Treatment response](../../data/treatmentResponse.omv) | 250 | 2 | Distinguish the 12 observations outside the IQR fences from the 12 with missing responses. |

## Verification and limits

The local QA bundle has SHA-256 `817576f1781368fa69bc3f9bfe304dc1a1ed15b5d5e018b447e6da919a93fbc2`.

| Check | Evidence |
|---|---|
| Structure and scope | Standard module review with additional numerical probes. The 14 registered implementations parsed. The relevant umbrella and sibling analysis differences were namespace or package substitutions. No analysis code was edited. |
| Preparation and packaging | Native prepare and an isolated local build succeeded. The QA build used cached macOS dependencies with dependency and remote installation skipped. Both archive manifests agree, all ZIP members passed CRC checks, all 18 workbook copies matched the nine source files and the packaged English and Turkish catalogs matched the regenerated JSON. |
| Desktop | Opened the nine workbook files extracted from the QA archive in jamovi. Checked the teaching notes, analysis names, counts and selected results. The final catalog rebuild contained byte-identical workbooks. The installed module and the existing checkout bundle were left in place. |
| Saved results | The [validator](../validate-gui-examples.R) passed 887 checks on the final extracted copies, covering nine notes, 27 analyses, 14 functions, 12 cached PNGs, saved settings and selected independent calculations. The original workbooks failed the new note requirement. Data, metadata and string tables where present matched their backups byte for byte. RProtoBuf printed a build-version warning for R 4.6.1 on R 4.6.0. |
| Regression suite | 2,149 expectations passed with source files available. No failures, warnings or skips. |
| R source archive | `R CMD check --no-manual` returned OK. Tests passed 1,908 expectations with 17 skips for unavailable source material. The R tarball excludes jamovi metadata, workbooks, data-raw and vignettes. |
| Release checks | `release_gate.py` reported zero blocking and zero advisory findings. 79 citations resolved, 49 imports checked, 14 native notice implementations, no dangling clearWith or render functions. Namespace smoke scanned 955 functions with no findings. No foreign umbrella resolution appeared in the 18 test files. |
| Translation | 4,078 catalog IDs, no PO/JSON drift or missing shipped strings under the gate, no translations predicted lost on regeneration. Sample Turkish clinical summaries and Bonferroni text passed the fallback checks. |
| Website | The isolated pkgdown build produced 23 articles and a reference index. The updated home page, final two changed articles and search index were regenerated. Pandoc flagged deprecated math options. The site was not published. |

The generated workbook results were readable on reopening. Some saved result nodes carry stale flags, so these checks do not establish a fresh calculation of every stored result. The newly built module was not installed over the user's copy. The new Data Library picker text, export paths, other platforms and a clean dependency installation remain untested. Synthetic consistency checks do not clinically validate the heuristics or establish predictive or treatment effects.

The histopathology workbook includes name, identifier and date fields. The umbrella data documentation describes simulated examples. The R dataset and workbook have differences in coding and completeness, including one additional workbook column and different `Death` labels. The exercise variables for the marker and grade comparisons agree. Confirm the exact workbook's source and permission for distribution before publication. These checks did not independently establish provenance. No record-level identifying information appears in this report or its test fixtures.

### Maintenance notes

The review used the repository module checklist and audit references for integration, notice coverage, jmvcore migration, coding, R6 and package practices. The library review guide informed the packaging checks, and the jamovi internationalization guide supplied the Turkish output checks. The [jamovi dataset guide](https://dev.jamovi.org/tutorial/tuts0110-module-datasets) and [weighting guide](https://dev.jamovi.org/tutorial/tuts0202b-weighted-data) describe the relevant module interfaces. The structural and localization checks cannot certify complete notice coverage or security. There was no separate penetration test or formal clinical validation.

Five shared helper definitions have no other literal references in the sibling's R code, tests or namespace. Check use in the umbrella before pruning any helper. See [R/utils.R:213](../../R/utils.R#L213), [R/utils.R:255](../../R/utils.R#L255), [R/utils.R:273](../../R/utils.R#L273), [R/utils.R:286](../../R/utils.R#L286) and [R/utils.R:294](../../R/utils.R#L294). Documentation regeneration in a scratch directory also changed example wrappers in 13 generated Rd files. The release checks used the repository copies.

## Reproduce the independent checks

| Script | Saved observations | Passed | Discrepancies |
|---|---|---:|---:|
| [Tables](./tables/verify.R) | [Table comparisons](./tables/results.csv) | 60 | 9 |
| [Quality](./quality/validate.R) and [independent EM fit](./quality/mcar_oracle.R) | [Quality comparisons](./quality/checks.csv) | 61 | 10 |
| [Displays](./displays/release-displays.R) | [Display comparisons](./displays/display-checks.csv) | 51 | 8 |

Run the following from the ClinicoPathDescriptives repository root with its dependencies available. Each script writes a CSV and exits with status 1 on a discrepancy. The temporary copy protects the recorded results. The quality tests used norm 1.0.11.1, naniar 1.1.0, classInt 0.4.11 and performance 0.18.2. The same 71 outcomes were also observed with locally available desktop dependencies including performance 0.16.0.

```sh
review_dir=$(mktemp -d)
export CPD_LIB="$review_dir/library"
mkdir -p "$CPD_LIB"
R CMD INSTALL --library="$CPD_LIB" .
cp -R data-raw/release-review-2026-12-23 "$review_dir/checks"
(cd "$review_dir/checks/tables" && Rscript --vanilla verify.R)
(cd "$review_dir/checks/quality" && Rscript --vanilla validate.R)
(cd "$review_dir/checks/displays" && Rscript --vanilla release-displays.R)
Rscript --vanilla data-raw/validate-gui-examples.R
```

## Before submission

1. Resolve the findings in the six high-priority analyses first. Recheck counts using each frequency path alone and together, missingness after column permutation, outlier flags after renaming, unit equivalence, reporting consistency and Venn population stability.
2. Repair the remaining numerical, labeling and stale-state problems. Use the repository's `/fix-function` workflow per analysis in the umbrella after approval. Preserve methods and thresholds. Capture the original failure, regenerate the sibling and require passing comparisons in both contexts.
3. Rebuild from a clean dependency set. Install that candidate in a separate profile and open the nine entries through its Data Library. Exercise valid → invalid → valid transitions, save and reopen, check plots and exports, and repeat the release checks. Resolve the example provenance question before sending a candidate to the library.
