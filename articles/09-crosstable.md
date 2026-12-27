# Cross Tables for Group Comparisons

## Compare recorded characteristics across groups

Open `histopathologyDescriptives.omv` in jamovi. Under **Exploration \>
ClinicoPath Comparisons \> Cross Tables**, select `Age`, `Sex`, `LVI`
(lymphovascular invasion) and `PNI` (perineural invasion) as **Dependent
Variables** and `Mortality5yr` as **Grouping Variable**. Try **NEJM**
and enable **Missing-value exclusion (NA)**.

This exercise compares the recorded *Alive* and *Dead* categories.
Confirm the time origin, follow-up and outcome coding before using a
fixed-time classification. Keep unknown status separate from known
survival. For censored follow-up, use a time-to-event analysis that
accounts for censoring. Cross Tables cannot estimate survival
probabilities.

The analysis uses one unweighted row per observation and assumes
independence. Repeated measurements, paired observations or multiple
specimens per patient need an analysis that accounts for their
dependence. For an overall cohort description without group comparisons,
use **Table One**.

``` r

library(ClinicoPathDescriptives)
data("histopathology", package = "ClinicoPathDescriptives")

journal <- crosstable(
  data = histopathology, vars = c("Age", "Sex", "LVI", "PNI"),
  group = "Mortality5yr", sty = "nejm", excl = TRUE
)
cat(as.character(journal$tablestyle4$content))
```

[TABLE]

N is the number of non-missing values. ¹Kruskal-Wallis. ²Pearson.
³Wilcoxon.

Continuous variables show the lower quartile, the median and the upper
quartile. Categorical variables show the proportion followed by the
count over the number of non-missing observations in that group for that
variable.

The F statistic of a continuous variable is a one-way analysis of
variance on the ranks. It approximates the Wilcoxon rank-sum test for
two groups and the Kruskal-Wallis test for three or more, which is what
the table footnote names, so its p-value can differ slightly from the
exact form of those tests. Categorical variables are tested with
Pearson’s chi-square test without continuity correction.

The three numbers for age are the lower quartile, median and upper
quartile. Read a categorical entry such as `0.346 27/78` as a proportion
followed by its numerator and denominator. The example uses complete
cases, so the denominators are the group totals. With exclusion off, the
denominator is the number of records in that group with a value for that
variable. For example, if 10 of 20 people in a group have a recorded
test result and two are positive, the entry is `0.200 2/10`. Only half
the group had a result. Report that coverage alongside the 20%
positivity among those with recorded results.

Check the group labels and sample sizes before copying a table. A
recorded group called *Overall* still describes only that group. Styles
that show a pooled column give it a separate heading when a group
already uses the usual heading. In **Comprehensive comparison**, a
recorded category called *N-Miss* keeps its label and the missing count
has a distinct label such as *Missing (NA)*.

## Match the style to the comparison

Changing `sty` can change the statistical method. Set the question and
analysis plan before comparing results across styles.

| Style | Continuous measurements | Categorical variables |
|----|----|----|
| Publication-ready (`"gtsummary"`, default) | `cont` selects mean (SD) or median (Q1, Q3). Tests use Wilcoxon rank-sum for two groups and Kruskal–Wallis for more. | `pcat = "chisq"` uses uncorrected Pearson, switching to Fisher when any expected count is below 5. `"fisher"` requests Fisher throughout. |
| Comprehensive comparison (`"arsenal"`) | `cont = "mean"` uses one-way ANOVA. `"median"` uses Kruskal–Wallis. | Uncorrected Pearson or Fisher according to `pcat`. |
| Clinical summary (`"finalfit"`) | Same continuous choices as Comprehensive comparison. | Pearson with Yates correction for 2 × 2, uncorrected Pearson for larger tables, or Fisher according to `pcat`. |
| `"nejm"`, `"lancet"`, `"hmisc"` | Quartiles and an F test on ranks. | Uncorrected Pearson. These styles ignore `cont` and `pcat`. |

For two groups, the ANOVA comparison of means assumes equal variances
and is equivalent to the pooled two-sample t-test. Rank tests compare
distributions. Interpreting them as comparisons of medians requires
similarly shaped distributions differing only in location. The F
approximation on ranks may give a different p-value from a direct rank
test.

If every value is 0.1 in one group and 0.2 in the other, both groups
have zero standard deviation. **Comprehensive comparison** and
**Clinical summary** can still report those means. They omit the
ordinary ANOVA p-value because the residual variance is zero. Check for
rounding or repeated group-level values before interpreting the
difference.

Quartile algorithms also differ. Publication-ready uses R quantile type
2, Comprehensive comparison and Clinical summary use type 7, and the
last three styles use type 8. Small samples can make these differences
visible.

**Check measurement types first.** Set numeric category codes to Nominal
or Ordinal in jamovi or convert them to factors in R. Publication-ready
can treat numeric variables with up to six distinct recorded whole
numbers as categorical. Clinical summary uses fewer than five distinct
whole numbers, counting missing as a distinct value. Other styles and
the standardized difference calculation treat numeric columns as
measurements. In the publication-ready table, a recorded category called
`(Missing)` keeps its label. Look for a separate `Missing (NA)` row for
unavailable observations.

## Check denominators and standardized differences

``` r

clinical <- crosstable(
  data = histopathology, vars = c("Age", "Sex", "LVI", "PNI"),
  group = "Mortality5yr", sty = "finalfit", excl = TRUE,
  cont = "median", pcat = "chisq", showSMD = TRUE, showSummary = TRUE
)
clinical$finalfitTable$asDF
```

    ##         label            levels                  g1                  g2
    ## 1 Total N (%)              <NA>           78 (31.8)          167 (68.2)
    ## 2         Age Median (Q1 to Q3) 51.0 (39.8 to 62.0) 48.0 (36.5 to 61.0)
    ## 3         Sex            Female           32 (41.0)           86 (51.5)
    ## 4        <NA>              Male           46 (59.0)           81 (48.5)
    ## 5         LVI            Absent           51 (65.4)           90 (53.9)
    ## 6        <NA>           Present           27 (34.6)           77 (46.1)
    ## 7         PNI            Absent           55 (70.5)          107 (64.1)
    ## 8        <NA>           Present           23 (29.5)           60 (35.9)
    ##                 total         p
    ## 1                 245        NA
    ## 2 49.0 (38.0 to 62.0) 0.2652577
    ## 3          118 (48.2) 0.1642699
    ## 4          127 (51.8)        NA
    ## 5          141 (57.6) 0.1195493
    ## 6          104 (42.4)        NA
    ## 7          162 (66.1) 0.3967628
    ## 8           83 (33.9)        NA

``` r

clinical$smdTable$asDF[, c("variable", "vtype", "smd", "absSMD")]
```

    ##       variable       vtype       smd    absSMD
    ## "Age"      Age  continuous 0.1533956 0.1533956
    ## "Sex"      Sex categorical        NA 0.2111828
    ## "LVI"      LVI categorical        NA 0.2358647
    ## "PNI"      PNI categorical        NA 0.1376160

In the bundled R data the first group (`g1`, Alive) contains 78 complete
cases and the second (`g2`, Dead) contains 167. LVI was present in 27/78
(34.6%) and 77/167 (46.1%) respectively. These are proportions with LVI
**within outcome groups**. To describe the proportion who died within
each LVI category, use `LVI` as the grouping variable and `Mortality5yr`
as the variable of interest, keeping the analysis population consistent.

With two groups, `showSMD = TRUE` adds standardized mean differences
(SMDs). For measurements, the numerator is the first group mean minus
the second and the denominator is the square root of the average of
their two sample variances. This uses means even if the main table shows
medians. For categories only the magnitude appears. A blank magnitude
can indicate insufficient variation. Use the original units and observed
proportions when judging whether differences matter.

## Adjust a family of tests

``` r

adjusted <- crosstable(
  data = histopathology, vars = c("Age", "Sex", "LVI", "PNI"),
  group = "Mortality5yr", sty = "gtsummary", excl = FALSE,
  cont = "median", pcat = "chisq", p_adjust = "holm", showSummary = TRUE
)
cat(as.character(adjusted$tablestyle3$content))
```

[TABLE]

All styles exclude missing group membership. The default `excl = FALSE`
uses each variable’s recorded values, so denominators may differ.
Setting `excl = TRUE` uses records complete across the retained
variables. Compare the eligible sample with the source cohort and
describe any systematic exclusions.

If only one group remains, check the filter and the recorded group
values. Keep the grouping variable out of **Dependent Variables**. The
analysis requires two or more populated groups and at least one variable
that the selected style can summarize.

Only Publication-ready applies `p_adjust`. The default `"none"` leaves
p-values unadjusted. Bonferroni and Holm target family-wise error.
Benjamini–Hochberg (`"BH"`) and Benjamini–Yekutieli (`"BY"`) target
false discovery rate under different dependence assumptions. These
adjustments cover tests in this table. They do not account for
additional analyses elsewhere. Report the family, method, actual group
sizes, summaries and observed differences.
