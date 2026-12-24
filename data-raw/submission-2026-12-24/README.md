# ClinicoPathDescriptives 1.2.0 submission review

The 24 December 2026 candidate addresses F01 through F31 in the module audit. All 14 analyses have targeted regression coverage. The code, R package and local macOS archive passed the checks below. Final desktop acceptance and clinical sign-off are outstanding. No release was published.

## Identify the candidate

Use `ClinicoPathDescriptives_1.2.0.jmo` with SHA-256
`5da2ad4697684cd071c4381e27e508ca29d28edcca05aa5f40f6e7319758e542`.
This is a local Apple silicon build using jamovi 28.19.0 and R 4.6.0. The version and package date remain those of the pending release, 1.2.0 and 2026-12-23. The [earlier candidate](../release-review-2026-12-24/README.md) with digest starting `0e6a333e` is superseded. Matching version numbers alone do not identify the tested source.

The compiler installed dependencies in a clean build directory. After two workbook panels were refreshed, a second compilation reused those dependencies. The installed R code and all dependency files matched byte for byte. Only build metadata and the two copies of each edited workbook changed between builds. The final archive passed CRC, path uniqueness, Finder metadata, manifest, catalog and dataset checks.

## What changed

| Audit findings | Analysis | Correction and regression case |
|---|---|---|
| F01–F03 | Age Pyramid | The report distinguishes observations from total weight, including a weight of 0.5. Indistinguishable age labels and non-finite sums are rejected. |
| F04–F05 | Alluvial | The condensation plot clears when the engine or weight changes. With four paths and 100 total frequencies, its rate goes from 4 to 100 and back to 4 as the row basis changes. Overflow cannot turn equal weights into zero shares. |
| F06–F08 | Benford | Eligibility at a 100-fold span is independent of decimal scaling. Clearing a selection clears output. Decimal and grouping marks remain distinguishable. |
| F09 | Categorize | The R recipe uses the same numeric codes as the analysis and histogram. Invalid configured input fails after old output clears. |
| F10–F11 | Single Variable Quality Check | Equivalent creatinine units produce equivalent screening flags. One missing or one observed measurement remains visible at percentage boundaries. |
| F12 | Chi-Square Post-Hoc Tests | The unrounded decision and the narrative agree even for p = 0.00511486 at a threshold of 0.0051. The effect-size sentence appears once. |
| F13–F17 | Cross Tables | All six styles keep named groups distinct from totals, including translated labels. Zero pooled residual variation suppresses ordinary ANOVA and its significance statement while retaining descriptives. Missing labels and denominators distinguish real categories and observed values. |
| F18–F20 | Multi-Variable Visual Quality | Little’s test on the 90-row fixture with and without 9,000 blank rows agrees with the independent EM reference of p = 0.05033984 at display precision. Descriptive counts include all rows. Old columns clear and numeric NA and NaN share a duplicate key. |
| F21 | Outlier Detection | Centered and scaled coordinates preserve standard Z-scores, flags, recorded row numbers and drivers for shifted measurements and extreme units. |
| F22–F23 | Categorical Summaries | Unicode blanks are missing. Selecting a different variable clears previous truncation notes. |
| F24–F26 | Continuous Summaries | A high-tie notice states the reason for skipping IQR screening. Near-endpoint percentages and very large histogram estimates remain interpretable. |
| F27 | Table One | Each style names the missing measure actually shown. A total frequency-table failure rejects the analysis. A surviving column retains its results with a warning. |
| F28–F29 | Variable Tree | Comma decimals preserve numeric proportions. The sample SD for the two opposite values at scales 10⁻²⁰⁰ and 10²⁰⁰ remains finite and positive. |
| F30–F31 | Venn | One shared case in 2,500 remains visible in the narrative. Changing the positive level refreshes the saved membership column. |

The six configured failure paths in Alluvial, Benford, Categorize, Cross Tables, Outlier Detection and Table One now signal errors. Empty selections and incomplete choices retain instructions. Partial results are allowed only when a usable analysis remains. No statistical default was changed.

### Clinical review

The pre-existing creatinine plausibility screen of 0.3 to 10 mg/dL was used as the common rule. Following the [National Kidney Foundation conversion](https://www.kidney.org/recommendations-implementing-ckd-epi-2021-race-free-egfr-calculation-guidelines-clinical), this corresponds to 3 to 100 mg/L, 26.52 to 884 µmol/L or 0.02652 to 0.884 mmol/L. The previous SI endpoints of 30 and 1,000 µmol/L treated equivalent measurements differently. The conversion supports numerical consistency only. The clinical owner should confirm the intended screening limits and the change in SI flags before publication. Neither a quality grade nor a plausibility flag establishes clinical validity.

## Test evidence

| Scope | Outcome |
|---|---|
| [Four regression files against the extracted final module](packed-final-suite.csv) | 323 assertions passed. The previous local build produced 126 failed assertions and four errors across the same four areas before repairs. |
| [Cleanly installed standalone package](installed-suite.csv) | 2,855 assertions passed. No skips, failures, errors or test warnings. |
| [Focused umbrella tests](parent-final.csv) | 1,422 assertions passed. The host reported an unavailable XQuartz display during package loading. |
| R CMD check --no-manual | Status OK. The source-package tests passed 2,614 assertions and skipped 17 checks that need the full source tree. The full checkout suite exercises those checks. |
| [Quality checks](checks.csv), [display checks](display-checks.csv), [table checks](results.csv) | All 71 + 59 + 69 comparisons passed. The three CSVs matched across bundled jmvcore 28.3, standalone 2.7.38 and compatibility 2.7.12. |
| [Setup and recovery](notice-matrix.csv) and [additional probes](probes.csv) | All 70 and 114 records matched across the same environments. These include deliberately invalid inputs. They are observations, so they do not increase the assertion count. |
| [Schema](schema.csv) and [bindings](contract.csv) | 234 options, 134 result items and 79 cited references. No signature or default mismatch. The release gate returned zero blocking and zero advisory findings. All 26 test files resolve to the intended package. The namespace smoke test scanned 982 functions. |
| Documentation and translations | The local pkgdown site and the updated guided article rendered. All 4,128 Turkish entries were populated and passed placeholder checks. The revised group labels and denominators were exercised in Turkish across six styles. Some external table headings and footnotes remain in English. Full linguistic review remains open. |

Shared utility functions have consumers in the umbrella package. The private pruning helper is called by two umbrella tests. They were retained. Long methods and the optional missing-value API migration remain maintenance work. Neither affects the numerical closure recorded above.

## Teaching workbooks and desktop acceptance

Nine GUI-saved workbooks contain 27 analyses, 14 functions, nine introductory notes and 12 cached PNG figures. The final archive passed 898 checks on the actual workbook copies. The two edited files were identical to their earlier copies outside one analysis stream and the HTML preview in each. The changed panels were refreshed programmatically from their saved options. The final jamovi R replay matched the complete Cross Tables HTML panel (5,319 characters) and the quality text panel (7,206 characters) exactly. The reader's logical field was restored to its jamovi nominal representation for replay.

In native jamovi, removing only `genetic_test_very_high_missing` changed the complete count from 21 to 56. Restoring and saving the selection returned 21 after reopening. The engine loaded a pre-existing 1.2.0 installation even with a temporary profile. This limits that observation to the exercise and save/reopen workflow. The final archive was independently tested in jamovi’s bundled R. The browser connection timed out during the isolated GUI retry.

For final desktop acceptance, use a clean application account with the candidate installed and verify the following.

1. Open **Multi-Variable Visual Quality**. Check 21 complete records and Test N = 205 of 205. Change the duplicate option and confirm the new Test N line survives recalculation. Remove the genetic test, confirm 56 complete records, restore it and reopen a saved copy.
2. Open **Histopathology Data Including Analysis**. Cross Tables should say the denominator uses non-missing observations for each variable in the group. Change complete-case exclusion and verify the corresponding group counts. Check the Alluvial panel after a change of engine and the membership output after editing a positive level.
3. Open the remaining seven Data Library entries, follow their exercises and verify cached figures and saved settings upon reopening. Repeat on additional supported platforms and the oldest supported desktop. Compatibility testing with an older R package does not qualify a desktop version.

## Reproduction

From the module root, run the following in a shell with the tested R libraries. Set `CPD_LIB` to the absolute path of the installed package library. For archive testing, use the extracted module's R directory with the host's bundled R and base dependencies. Run the workbook reader in standalone R with jmvReadWrite and RProtoBuf installed. Use the same temporary replay directory in both environments.

```sh
python3 data-raw/release-review-2026-12-24/check-archive.py ClinicoPathDescriptives_1.2.0.jmo
export CPD_REPLAY_DIR="$(mktemp -d)"
Rscript --vanilla data-raw/validate-gui-examples.R
Rscript --vanilla data-raw/submission-2026-12-24/replay-workbooks.R
Rscript --vanilla data-raw/submission-2026-12-24/run-regressions.R
CPD_FULL=yes Rscript --vanilla data-raw/submission-2026-12-24/run-regressions.R
```

## Submission handoff

The [jamovi distribution guide](https://dev.jamovi.org/tutorial/tuts0111-distributing-modules) and [submission form](https://dev.jamovi.org/submit) describe the repository and maintainer confirmation process. The intended source is [sbalci/ClinicoPathDescriptives](https://github.com/sbalci/ClinicoPathDescriptives). The local changes, including new test and example files, must be present on the published revision before requesting review. Review the [release workflow](../../.github/workflows/release.yaml) before pushing. Changes to DESCRIPTION or jamovi/0000.yaml on the default branch can publish a release. No commit, push, tag or submission was made.

Suggested review note

> ClinicoPathDescriptives 1.2.0 provides 14 descriptive and data quality analyses under Exploration. Nine guided Data Library examples demonstrate 27 saved analyses. The update corrects group and missing-value denominators, unit handling, numerical edge cases, and results after editing options. Reviewers can start with Histopathology Data Including Analysis and Multi-Variable Visual Quality.
