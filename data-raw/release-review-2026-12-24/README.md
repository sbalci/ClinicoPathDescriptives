# ClinicoPathDescriptives 1.2.0 release retest

> Superseded by the [submission review and final archive digest](../submission-2026-12-24/README.md). The results below refer only to the earlier build.

The 24 December 2026 build passes the local release checks on macOS arm64 with jamovi 28.19.0. All 27 discrepancies in the [original review](../release-review-2026-12-23/README.md) were reproduced on the previous code and resolved on the same fixtures. The 14 analyses retain their existing defaults, methods and screening thresholds. No library submission was made.

For this earlier test record, the team used the freshly built `ClinicoPathDescriptives_1.2.0.jmo`. An earlier file with the same version lacked the updated examples and had the original calculation errors.

| Artifact | SHA-256 |
|---|---|
| Tested clean build | `0e6a333e5e8eb3f46c85722ed7d92397260f74ca04fdc3d0d33059f70143b905` |
| Superseded local build | `9056f9b10816e0c2709455eaef3b75f174a0a5c40f3848e1d93a0e425aacdbf9` |

## Independent comparisons

| Cases | Previous pass count | Current pass count |
|---|---:|---:|
| [Tables and tests](results.csv) | 60/69 | 69/69 |
| [Quality, outliers, digit frequencies and categorization](checks.csv) | 61/71 | 71/71 |
| [Plots and sets](display-checks.csv) | 51/59 | 59/59 |
| Total | 172/199 | **199/199** |

The same scripts ran against a standalone installation with jmvcore 2.7.38 and performance 0.18.2, the standalone installation with jmvcore 2.7.12, and the extracted module using jamovi’s own R with jmvcore 28.3 and performance 0.16.0. The three sets of result CSVs agreed byte for byte. The counts above include each case once.

### Which results changed

| Analysis | Correction and evidence |
|---|---|
| Chi-Square Post-Hoc Tests | Frequencies 32, 18, 23 and 27 give N = 100 and Pearson p = 0.07044043 using Counts, dataset weights or both with the same source. Conflicting inputs stop the calculation. A p-value of 0.049973 is displayed as 0.04997 near 0.05. A previous homogeneous-pair note clears. |
| Alluvial Diagrams | Path weights 1, 2 and 3 give a largest share of 50% when both inputs refer to the same frequencies. Different weights trigger an error. |
| Table One | Four source rows totaling 100 observations are labeled separately. Weighted reruns in Table One, Chi-Square Post-Hoc Tests, Alluvial Diagrams and Variable Tree restore the source rows before another expansion. |
| Cross Tables | A recorded level named `(Missing)` stays separate from eight missing records. One multiple-testing guide remains. |
| Summary of Categorical Variables | Weighted prose distinguishes valid weight, total weight, positive-weight rows and source missingness. Records with zero weight cannot justify a claim that all source rows are complete. |
| Summary of Continuous Variables | Subtracting a common origin before scaling preserves SD, moments and Shapiro inference after adding 10¹⁶ to the fixture. Small nonzero SDs retain useful precision. |
| Multi-Variable Visual Quality | With two incomplete columns among 33, both orders give χ²(64) = 68.04 and p = 0.3415, agreeing with the independent EM calculation. The test stops for unsafe pattern encodings. Duplicate guidance calls for verifying the observation unit and study key. |
| Single Variable Quality Check | The age-in-years rule skips hours. Equivalent height and creatinine units agree. A failed plausibility rule precludes an all-clear. Completely unobserved fields require investigation. The distribution footnote clears on recovery. Both quality analyses count blank labels consistently. |
| Outlier Detection | Renaming a measurement to `Row` preserves all 12 ETI and 8 HDI flags. A sample can yield more or fewer flags than a full-data fit. |
| Benford Analysis | Positive values from 6 to 600 now meet the exact two-decade range check, as do the rescaled fixtures. |
| Age Pyramid | Invalid breaks and empty or entirely missing inputs clear the previous table rows, plot states and narratives. |
| Variable Tree | Empty labels have a separate display category. The report distinguishes visible combinations from all observed combinations, handles nodes with no finite summaries and restores previously hidden results. |
| Venn Diagram | Numeric NaN is excluded. A recorded text category named “NaN” is preserved. Selecting a different positive level keeps the recorded population stable. |
| Categorize Continuous Variables | Existing boundary, quantile and natural-break checks remained green. No calculation change was necessary. |

## Integration and desktop checks

- The [installed-package suite](suite.csv) passed 2,523 assertions without failures, errors, warnings or skips. A separate focused run in the parent package passed 1,036 assertions. Seven assertions in older tests were revised to verify the corrected weighting terms, sampling caveat and single-observation SD explanation.
- `R CMD check --no-manual` returned OK. The source archive passed 2,282 assertions with 17 skips for tests requiring excluded source material. The [analysis inventory](schema.csv) covers 234 named settings and 134 result items. The [binding check](contract.csv) found no missing or extra arguments or differences among comparable explicit defaults. All 79 cited references resolve.
- [70 setup and recovery records](notice-matrix.csv) and [114 additional records](probes.csv) matched across the three environments. Invalid cases intentionally produce errors. These records are observations, not 184 independent numerical assertions. The 14 first-group recoveries matched their valid baselines. The 28 second-group recoveries matched the original visible outputs and notices. Age Pyramid, Venn and Benford retained hidden welcome text after reselection. Serialization checks also covered the distribution note, Variable Tree visibility, and four output columns in Categorize, Venn and Outlier Detection.
- The standalone package declares the direct API floors for gt, naniar and jmvcore. The unused purrr import was removed. The installed namespace scan checked 964 functions. All 22 test files resolve to the intended package. Shared utilities still used by other analyses were retained. The final generator preview showed only its normal three catalog refreshes.
- The jamovi compiler installed dependencies into an empty temporary build library. Both manifests, archive integrity, all 18 copies of the nine workbooks, and both runtime catalogs were verified. All 4,115 Turkish entries were populated and the placeholder checks passed. The English catalog uses source fallback for 4,089 entries. The local site build rendered all 23 articles.
- The archive was unpacked into a separate jamovi profile. All nine Data Library entries opened with their introductory exercises and expected analysis counts. The [validator](../validate-gui-examples.R) passed 890 checks on the source and on the archive copies, including 27 saved analyses across 14 functions and 12 cached PNGs.
- In Treatment Response, clearing `ResponseValue` removed the old figures. Restoring it, saving a separate copy and reopening it recovered N = 238, 12 missing, mean −6.62, SD 61.65 and median −13.30. The HTML export contained these results and the second analysis. The workbook validator also passed after substituting this reopened copy.
- In Age Pyramid, custom breaks of 150 and 160 produced a range error. The earlier values cleared. Empty table and plot headings can remain while the input is invalid. Restoring five-year bins removed the error and recovered 485 observations and the split-panel chart.

## Example provenance and limits

The [data comparison](histopathology-origin.R) checks 38 columns against the simulated dataset recorded in repository commit `92eecda`. That commit describes the sample in `R/data.R`. After matching the label encodings, 9,499 cells agree exactly and one differs by 2.22 × 10⁻¹⁶. All missing positions match. A complete original generation script was unavailable.

The workbook-only field `Gender2` duplicated `Death` in all 250 rows. It was renamed `Death_duplicate` in jamovi with an exclusion note. Use `Sex` for the age pyramid. The observation and string data were byte-identical before and after this correction. The only metadata edits were the name, corresponding label key and description. The packaged library copy showed the new name and note.

The installed jamovi 28.19.0 application was exercised on macOS arm64. The minimum desktop version 2.7.27, other operating systems and the exact historical gt and naniar floors were not exercised. The older jmvcore run covers R interfaces only. The independent sparse Benford comparison issued the expected chi-square approximation warning. UpSetR emitted three ggplot2 deprecation warnings. These runs do not establish clinical validity or acceptance by the jamovi library.

## Reproduction

From the module root, with the dependencies in [DESCRIPTION](../../DESCRIPTION), run the [original independent checks](../release-review-2026-12-23/README.md#reproduce-the-independent-checks) in a fresh temporary copy to preserve the baseline. To verify the local package and workbooks, run the following commands. The archive check needs Python 3 with PyYAML and the packages listed in the workbook validator. The provenance check requires local Git history.

```sh
Rscript --vanilla data-raw/validate-gui-examples.R
Rscript --vanilla data-raw/release-review-2026-12-24/histopathology-origin.R .
python3 data-raw/release-review-2026-12-24/check-archive.py
```
