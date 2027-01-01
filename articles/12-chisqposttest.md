# Chi-Square Post-Hoc Tests for Clinicopathological Research

## Which grades differ in their distribution across groups?

In jamovi, open **Histopathology Data Including Analysis** and
double-click the last analysis. The saved example uses `Grade_Level` for
**Rows**, `Group` for **Columns** and **Holm** for pairwise adjustment.
**Expected values**, **Residuals analysis**, **Residual plot** and
**Detailed comparison tables** are enabled. Turn on **Assumptions
check** to explore the additional output. Leave **Counts** empty and
dataset weights off for these individual records.

Use this analysis for two categorical variables with mutually exclusive
levels and independent observations. A patient contributing several
biopsies can violate independence. Define a patient-level observation or
choose a model for clustered data. An ordered grade is treated as a
category here. A test for a linear trend would address a different
question.

``` r

library(ClinicoPathDescriptives)
data("histopathology", package = "ClinicoPathDescriptives")

grades <- chisqposttest(
  data = histopathology,
  rows = "Grade_Level", cols = "Group",
  posthoc = "holm", sig = 0.05, testSelection = "auto",
  exp = TRUE, showResiduals = TRUE, showDetailedTables = TRUE,
  showAssumptionsCheck = TRUE
)
grades$contingencyTable$asDF
```

    ##         rowLevel type[observed] type[expected] 1[observed] 1[expected]
    ## "1"         high       Observed       Expected          56    44.62500
    ## "2"          low       Observed       Expected          33    36.94758
    ## "3"     moderate       Observed       Expected          30    37.42742
    ## "total"    Total       Observed       Expected         119   119.00000
    ##         2[observed] 2[expected] total[observed] total[expected]
    ## "1"              37    48.37500              93              93
    ## "2"              44    40.05242              77              77
    ## "3"              48    40.57258              78              78
    ## "total"         129   129.00000             248             248

``` r

grades$chisqTable$asDF
```

    ##                                              stat    value df           p
    ## "1" Pearson chi-square (no continuity correction) 9.218758  2 0.009957999
    ##      cramersV
    ## "1" 0.1928015

The R example has 248 complete observations out of 250. Under
independence, the expected count for high grade in the control group is
`93 × 119 / 248 = 44.625`. The observed count is 56. Pearson’s overall
test gives χ² = 9.219 with 2 degrees of freedom and p = 0.00996. The
association describes the sample. Cramér’s V in the same row is 0.193.
Grade may have been assessed before treatment, and these counts cannot
establish a treatment effect.

In jamovi the categories of the column variable stand across the top,
and the observed and expected counts are stacked in each row. The last
row and column give the totals. In R each category has one column per
statistic, numbered by the position of the category. Here `1[observed]`
holds the observed Control counts and `2[expected]` the expected
Treatment counts.

Records with a missing row category, column category or required
frequency are always excluded, and a notice gives their number. Verify
the missing-value codes on import. Adding an explicit *Unknown* level
changes the hypothesis and can change the degrees of freedom.

The overall decision uses the unrounded p-value. For example, the two
columns of a 2 × 2 table contain counts (5, 22) and (21, 19).
Uncorrected Pearson gives p ≈ 0.005115. At a prespecified significance
level of 0.0051 the result is above the threshold. Reporting only 0.005
would suggest the opposite decision. Inspect the numeric p-value in the
test table when drafting a report.

## Read the comparisons and residuals separately

``` r

pairs <- grades$posthocTable$asDF
pairs[, c("comparison", "test_method", "p", "padj", "effect_size")]
```

    ##         comparison test_method           p       padj effect_size
    ## 1      high vs low  Chi-square 0.024092713 0.04818543  0.17300027
    ## 2 high vs moderate  Chi-square 0.004600901 0.01380270  0.21670031
    ## 3  low vs moderate  Chi-square 0.577476841 0.57747684  0.04474526

``` r

grades$residualCells$asDF
```

    ##     rowLevel    type[residual] 1[residual] 2[residual]
    ## "1"     high Adjusted residual    2.986436   -2.986436
    ## "2"      low Adjusted residual   -1.084418    1.084418
    ## "3" moderate Adjusted residual   -2.033178    2.033178

**Pairwise tests** run when the overall p-value is below `sig` and at
least one variable has three or more observed levels. Each grade pair
retains the group columns. Here 56/93 high-grade cases (60.2%) are in
the control group, compared with 30/78 moderate-grade cases (38.5%) and
33/77 low-grade cases (42.9%). The Holm-adjusted p-values are 0.0138 for
high versus moderate, 0.0482 for high versus low and 0.5775 for low
versus moderate. A large p-value leaves uncertainty about the size of a
difference.

If both variables have at least three levels, the module adjusts row and
column comparisons together. A 3 × 3 table generates six tests. A 2 × 2
table needs only the overall test. More than 500 comparisons disables
pairwise testing. Choose the correction before examining results.

| `posthoc` | What it does |
|----|----|
| `"bonferroni"` (default) | Multiplies each raw p-value by the family size, capped at 1, for family-wise error control. |
| `"holm"` | Uses a step-down correction for family-wise error control. |
| `"fdr"` | Uses Benjamini–Hochberg to target the expected false discovery proportion under its dependence assumptions. |
| `"none"` | Disables pairwise tests. |

The numeric `p` column holds the original comparison p-values. Use
`padj` for decisions within this family. Additional analyses across
markers or subgroups may require a wider multiplicity plan.

**Adjusted standardized residuals** show where counts exceeded or fell
below their expectations in the whole table. The high-grade cells have
residuals of about +2.99 for control and −2.99 for treatment. A single
excess forces changes elsewhere because the margins constrain the
counts. These two residuals do not represent independent discoveries. In
jamovi an asterisk marks the cells beyond the cutoff, and the note below
the table gives the cutoff and the number of such cells. The R printout
has no asterisk, so compare the values with the cutoff in the note.

- Enable **Residual plot** (`plot = TRUE`) for a heatmap. The sign gives
  the direction of the deviation and its absolute value gives the
  magnitude.
- The default `residualsCriterion = "bonferroni"` uses a two-sided
  normal cutoff adjusted for the number of cells (one contrast for a 2 ×
  2 table). With six cells and `sig = 0.05` the cutoff is about 2.64.
- `residualsCriterion = "fixed"` uses `residualsCutoff` (default 2) as
  an exploratory threshold with no correction for the number of cells.
  Sparse tables can make the normal approximation unreliable even with
  an exact overall test.

## Choose the test and report uncertainty

With `testSelection = "auto"` the overall test is **uncorrected
Pearson** even for a sparse table. Inspect expected counts before
relying on its approximation. A pairwise table with any expected count
below 5 triggers Fisher’s test in automatic mode. `"chisquare"` requests
Pearson throughout. `"fisher"` requests Fisher’s test for the whole
table and the pairs.

``` r

biopsies <- data.frame(
  arm = factor(c("A", "A", "B", "B")),
  event = factor(c("Present", "Absent", "Present", "Absent")),
  cases = c(3, 17, 0, 18)
)
sparse <- chisqposttest(
  data = biopsies, rows = "arm", cols = "event", counts = "cases",
  testSelection = "fisher", posthoc = "none", exp = TRUE, seed = 42
)
sparse$chisqTable$asDF
```

    ##                    stat value df         p cramersV
    ## "1" Fisher's exact test    NA NA 0.2318634 0.277746

In this synthetic example 3 of 20 versus 0 of 18 had the event. Fisher’s
two-sided p-value is about 0.232. With so few events the data leave
substantial uncertainty. Report both denominators and the zero count.

If exact computation fails, the analysis tries a seeded Monte Carlo
estimate and can fall back to Pearson with a warning. Check the method
actually shown for each test and report the seed and simulation count
for simulated results.

Pairwise effect sizes are nonnegative association measures (absolute phi
for 2 × 2 tables or Cramér’s V for larger subtables). Use the observed
proportions to convey direction. `phiCI = TRUE` requests pointwise 95%
bootstrap intervals. Record the `seed` for reproducibility. An interval
can be unstable near zero or with sparse cells. Its coverage is separate
from the p-value adjustment.

## Count aggregated cases once

**Turn off dataset weights before selecting Counts.** Use one
nonnegative whole-number frequency for each combination of categories.
Selecting the same column for dataset weights and **Counts** applies its
frequency once. Different sources stop the analysis. Resolve the
discrepancy before interpreting a p-value. Percentages, survey weights
and patient identifiers are unsuitable as counts.

``` r

freq <- data.frame(
  grade = factor(c("I", "II", "I", "II")),
  site = factor(c("A", "A", "B", "B")),
  cases = c(32, 18, 23, 27)
)
counted <- chisqposttest(
  data = freq, rows = "grade", cols = "site", counts = "cases",
  posthoc = "none", exp = TRUE
)
cells <- counted$contingencyTable$asDF
cells
```

    ##         rowLevel type[observed] type[expected] 1[observed] 1[expected]
    ## "1"            I       Observed       Expected          32        27.5
    ## "2"           II       Observed       Expected          18        22.5
    ## "total"    Total       Observed       Expected          50        50.0
    ##         2[observed] 2[expected] total[observed] total[expected]
    ## "1"              23        27.5              55              55
    ## "2"              27        22.5              45              45
    ## "total"          50        50.0             100             100

``` r

counted$chisqTable$asDF
```

    ##                                              stat    value df          p
    ## "1" Pearson chi-square (no continuity correction) 3.272727  1 0.07044043
    ##      cramersV
    ## "1" 0.1809068

``` r

stopifnot(cells[cells$rowLevel == "Total", "total[observed]"] == sum(freq$cases))

# Check the same four rows with the same dataset weight enabled.
attr(freq, "jmv-weights") <- as.integer(freq$cases)
attr(freq, "jmv-weights-name") <- "cases"
matched <- chisqposttest(
  data = freq, rows = "grade", cols = "site", counts = "cases",
  posthoc = "none", exp = TRUE
)
stopifnot(identical(matched$contingencyTable$asDF, counted$contingencyTable$asDF))
```

Here four input rows represent 100 cases. The overall Pearson p-value is
about 0.0704. Check the grand total before interpreting a saved
analysis. A large table shows at most 250 cells and 25 categories of the
column variable. A note then says how many are shown. The tests and
totals use every category.

Use the numeric overall and pairwise tables for further calculations,
especially when a rounded p-value is close to `sig`. **Detailed
comparison tables** adds the counts, expected counts and row percentages
behind each pairwise test. The optional educational panels, glossary,
clinical summary and report sentences can help explain the output. Check
each draft against the group labels, counts, method actually used and
adjusted p-values.

## References

- Agresti, A. (2018). *An Introduction to Categorical Data Analysis*.
  3rd edition.
- Benjamini, Y., & Hochberg, Y. (1995). Controlling the false discovery
  rate. *Journal of the Royal Statistical Society, Series B*, 57(1),
  289–300.
- Holm, S. (1979). A simple sequentially rejective multiple test
  procedure. *Scandinavian Journal of Statistics*, 6(2), 65–70.
- Cramér, H. (1946). *Mathematical Methods of Statistics*. Princeton
  University Press.
