# Nine guided examples in jamovi

Open **☰ → Open → Data Library → ClinicoPathDescriptives**. Pick a
workbook below and read its first note. Double-click a result to see the
selected variables and options. Save a copy before changing anything.
Reopen the original from the library to reset it.

The nine files contain 27 analyses. Start with a denominator you can
verify by hand. The optional R examples use the corresponding bundled R
dataset.

## 1. Summary of Categorical Variables

Find `biomarker_optional` in the frequency table. There are 22 low, 58
normal and 40 high results. The other 180 of 300 records have no result.

| Question | Calculation | Answer |
|----|----|----|
| Among recorded results, what share are high? | 40 / (22 + 58 + 40) | 33.3% |
| Among all records, what share have a recorded high result? | 40 / 300 | 13.3% |

The two percentages answer different questions. Neither tells you how
many unmeasured specimens would have tested high. Deselect all variables
except this marker. The denominators should remain the same. The
separate empty variables `future_test` and `filter_fail` have no valid
percentage.

## 2. Table One

The four saved analyses use different variables as well as different
layouts. Compare like with like by changing only the **Table style** in
the first analysis. Next open the third and check `Hemoglobin`, `WBC`,
`Ki67` and `CA199`. Joint exclusion removes 27 records, leaving 123 of
150. Turn off exclusion. Each variable can now use the records available
for it. The last analysis shows simple categorical frequencies.

## 3. Summary of Continuous Variables

1.  Compare the means and medians for `age_normal` and `weight_normal`.
    Enable distribution diagnostics in the second analysis for
    `psa_mild_skew` and `crp_moderate_skew`. Inspect their tails.
2.  In **Categorize Continuous Variables**, four quantile groups contain
    54, 51, 55 and 40 ages. The boundary ages 58, 65 and 73 belong to
    the lower adjacent interval. Ties prevent four equal groups. Try
    **Equal intervals** with the same number of groups. These are
    descriptive bins, with no clinical cutoffs implied.
3.  Open **Outlier Detection** for `hemoglobin_few_outliers` and
    `glucose_many_outliers`. Under **Composite**, a 0.5 threshold
    requires two of the three active methods. The saved table flags 32
    of 200 rows. Compare robust Z, IQR and Mahalanobis flags for the
    same row. The last method examines the two measurements jointly.
    Check units and source values before deciding how to handle flagged
    observations.

## 4. Single Variable Quality Check

The saved analyses examine `study_site`, `age_perfect` and
`alt_high_outliers`. Change the rare-category threshold on the site
analysis. Inspect the individual flags in the ALT analysis. A repeated
site code is expected and can occur in unrelated records. A quality
grade is a screening aid. Verify the variable, population and units
before using a plausibility check, and disable it for unsupported units.

## 5. Multi-Variable Visual Quality

All 27 selected variables are jointly present in 21 of 205 rows. Remove
only `genetic_test_very_high_missing`. There are now 56 complete rows.
Restore it and check that the count returns to 21. The full selection
has 205 rows with at least one observed eligible numeric measurement, so
Little’s test uses 205 rows. This is a different denominator from the
number of complete records.

Restrict the selection to `age_perfect`, `tumor_size_low_missing` and
`psa_moderate_missing`. The complete-case count rises to 167. The
records themselves are unchanged. Before combining repeated identifiers,
check whether they represent distinct visits, lesions or specimens.

Turn on the missing-value analysis. Compare the reported **Test N** for
Little’s test with the complete-case count. For each selected numeric
field, a partially observed record can contribute information about the
other fields. A row missing every eligible numeric field still
contributes to the overall missingness report. If the test is
unavailable, read the reason before drawing any conclusion about
missingness.

## 6. Benford Analysis

Start with `population_size` and one leading digit. Change **Number of
digits** to two. You are now comparing 90 possible prefixes in place of
nine. Check the expected counts and the warning on sampling noise. The
separate `psa_level` example has 460 usable values at two digits and
many sparse bins. Check precision, zeros and the collection process
before drawing conclusions. A departure does not establish fabrication.

## 7. Age Pyramid

Of 500 records, 15 have no age. Both plots use the other 485 records.
Change **Bin width** from 5 to 10 and compare neighboring bands. Check
that the total stays at 485. For percentages, read the denominator
setting first. A within-sex percentage describes the age mix of that
sex. A percentage of the entire cohort also reflects the relative group
sizes.

## 8. Histopathology Data Including Analysis

Start at Table One and work down to the ninth result. One row represents
one simulated record. Dataset weights are off. Use `Sex` for the age
pyramid and `Mortality5yr` for the grouped table. Exclude
`Death_duplicate` from analyses. It repeats `Death` and was labeled
`Gender2` in older copies. Including both outcome columns could make a
prediction look perfect.

| Saved analysis | What to check |
|----|----|
| Table One | Joint exclusion across the five selected variables retains 245 of 250 rows. |
| Alluvial Diagrams | Follow one path from T stage through invasion markers to recorded vital status. Axis order alone does not imply chronology. |
| Age Pyramid | 248 rows have both age and sex. Compare with the separate age workbook. |
| Cross Tables | The NEJM layout compares four variables by `Mortality5yr` on 245 rows. The label alone cannot establish a five-year endpoint. |
| Summary of Continuous Variables | Age is recorded for 249 rows. Compare with the joint counts above. |
| Summary of Categorical Variables | Check the missing value for each marker separately. |
| Variable Tree | Inspect pruning by category and minimum size before counting displayed branches. |
| Venn Diagram | Select **Present** for both markers. Among 248 complete records, 37 have both lymphovascular invasion (LVI) and perineural invasion (PNI). |
| Chi-Square Post-Hoc Tests | Inspect adjusted residuals and three pairwise comparisons for `Grade_Level` by `Group`. |

In the last analysis there are 248 complete records again, but their
identities differ from the Venn sample. Only 246 records qualify for
both. Leave **Counts** empty. Each row already represents one
observation. For aggregated data, use one frequency source. Selecting
the same frequency column twice applies it once. Conflicting frequency
columns prevent the analysis.

``` r

data("histopathology", package = "ClinicoPathDescriptives")
d <- histopathology
markers <- complete.cases(d[c("LVI", "PNI")])
groups <- complete.cases(d[c("Grade_Level", "Group")])
stopifnot(sum(markers) == 248, sum(groups) == 248, sum(markers & groups) == 246)
tab <- with(d, table(Grade_Level, Group))
tab
```

    ##            Group
    ## Grade_Level Control Treatment
    ##    high          56        37
    ##    low           33        44
    ##    moderate      30        48

The high-grade Control cell has 56 records. Under independence the
expected count is 93 × 119 / 248, about 44.6. The overall Pearson test
gives χ²(2) = 9.219, p = 0.00996. This tests association, with no
assumption of linear ordering among the three labels.

``` r

overall <- chisq.test(tab, correct = FALSE)
overall
```

    ## 
    ##  Pearson's Chi-squared test
    ## 
    ## data:  tab
    ## X-squared = 9.2188, df = 2, p-value = 0.009958

``` r

pairs <- combn(rownames(tab), 2, simplify = FALSE)
raw <- vapply(pairs, function(i) {
  chisq.test(tab[i, ], correct = FALSE)$p.value
}, numeric(1))
data.frame(
  contrast = vapply(pairs, paste, character(1), collapse = " vs "),
  unadjusted = raw,
  Holm = p.adjust(raw, "holm"),
  Bonferroni = p.adjust(raw, "bonferroni")
)
```

    ##           contrast  unadjusted       Holm Bonferroni
    ## 1      high vs low 0.024092713 0.04818543 0.07227814
    ## 2 high vs moderate 0.004600901 0.01380270 0.01380270
    ## 3  low vs moderate 0.577476841 0.57747684 1.00000000

Switch **Post-hoc method** from Holm to Bonferroni. For high versus low,
the adjusted p-value changes from 0.0482 to 0.0723. Observed counts,
expected counts and the overall test stay fixed. The residual criterion
controls a different set of comparisons. Choose the method before
interpreting findings.

## 9. Treatment Response

Of 250 records, 238 have a recorded `ResponseValue` and 12 are missing.
The mean is −6.62 and the median is −13.30. The first analysis flags 12
recorded values beyond the IQR fences. These 12 values are distinct from
the 12 missing observations. Compare them with the consensus check in
the second analysis. Without an endpoint definition, measurement scale,
time window and comparator, these values cannot establish treatment
benefit.

For a worked analysis with explicit handling of unknown outcomes, see
the [clinical
workflow](https://www.serdarbalci.com/ClinicoPathDescriptives/articles/clinical-workflow.md).
