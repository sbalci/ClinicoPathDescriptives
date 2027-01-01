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
journal$tangramTable
```

| Cross Table - Mortality5yr (NEJM) |  |  |  |  |  |  |  |
|:---|----|----|:---|:---|----|----|----|
|  |  |  | Mortality5yr |  |  |  |  |
| Variable |  | N | Alive | Dead | Statistic | df | p |
| N |  |  | 78 | 167 |  |  |  |
| Age | Q1 / median / Q3 | 245 | 39.0 / 51.0 / 62.1 | 36.2 / 48.0 / 61.0 | 1.2423 | 1, 243 | .266^(a) |
| Sex | Male | 245 | 0.590 (46/78) | 0.485 (81/167) | 2.3351 | 1 | .126^(b) |
| LVI | Present | 245 | 0.346 (27/78) | 0.461 (77/167) | 2.8744 | 1 | .090^(b) |
| PNI | Present | 245 | 0.295 (23/78) | 0.359 (60/167) | 0.9847 | 1 | .321^(b) |
| *Note.* Continuous variables show the lower quartile, the median and the upper quartile. Categorical variables show the proportion followed by the count over the number of non-missing observations in that group for that variable. |  |  |  |  |  |  |  |
| *Note.* The F statistic of a continuous variable is a one-way analysis of variance on the ranks. It approximates the Wilcoxon rank-sum test for two groups and the Kruskal-Wallis test for three or more; its p-value can differ slightly from the exact form of those tests. Categorical variables are tested with Pearson's chi-square test without continuity correction. |  |  |  |  |  |  |  |
| *Note.* A variable with two categories is shown by its second category only. |  |  |  |  |  |  |  |
| ^(a) Wilcoxon rank-sum test, F approximation |  |  |  |  |  |  |  |
| ^(b) Pearson's chi-square test without continuity correction |  |  |  |  |  |  |  |

The three numbers for age are the lower quartile, median and upper
quartile. A variable with two categories is shown by its second category
only. Read a categorical entry such as `0.346 (27/78)` as a proportion
followed by its numerator and denominator. The example uses complete
cases, so the denominators are the group totals. With exclusion off, the
denominator is the number of records in that group with a value for that
variable. For example, if 10 of 20 people in a group have a recorded
test result and two are positive, the entry is `0.200 (2/10)`. Only half
the group had a result. Report that coverage alongside the 20%
positivity among those with recorded results.

Check the group labels and sample sizes before copying a table. A
recorded group called *Overall* still describes only that group. Styles
that show a pooled column give it a separate heading when a group
already uses the usual heading. In **Comprehensive comparison**, a
recorded category called *N-Miss* keeps its label and the missing count
has a distinct label such as *Missing (NA)*.

The jamovi table follows your number format and theme, and copies into a
document as a table. The test behind each p-value is a footnote. To see
the table in the typography of the journal, tick **Styled table** below
**Table style**. In R, set `styledTable = TRUE` and read `tablestyle4`.
The numbers are the same.

``` r

styled <- crosstable(
  data = histopathology, vars = c("Age", "Sex", "LVI", "PNI"),
  group = "Mortality5yr", sty = "nejm", excl = TRUE, styledTable = TRUE
)
cat(as.character(styled$tablestyle4$content))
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
two groups and the Kruskal-Wallis test for three or more; its p-value
can differ slightly from the exact form of those tests. Categorical
variables are tested with Pearson’s chi-square test without continuity
correction.

In R, read `gtsummaryTable`, `arsenalTable` or `finalfitTable` for the
first three styles below. NEJM, Lancet and Quartile summary share
`tangramTable`. Its title names the style you chose.

## Match the style to the comparison

Changing `sty` can change the statistical method. Set the question and
analysis plan before comparing results across styles.

| Style | Continuous measurements | Categorical variables |
|----|----|----|
| Publication-ready (`"gtsummary"`, default) | `cont` selects mean (SD) or median (Q1, Q3). Tests use Wilcoxon rank-sum for two groups and Kruskal–Wallis for more. | `pcat = "chisq"` uses uncorrected Pearson, switching to Fisher when any expected count is below 5. `"fisher"` requests Fisher throughout. |
| Comprehensive comparison (`"arsenal"`) | `cont = "mean"` uses one-way ANOVA. `"median"` uses Kruskal–Wallis. | Uncorrected Pearson or Fisher according to `pcat`. |
| Clinical summary (`"finalfit"`) | Same continuous choices as Comprehensive comparison. | Pearson with Yates correction for 2 × 2, uncorrected Pearson for larger tables, or Fisher according to `pcat`. |
| NEJM (`"nejm"`), Lancet (`"lancet"`) and Quartile summary (`"hmisc"`) | Quartiles and an F test on ranks. | Uncorrected Pearson. These styles ignore `cont` and `pcat`. |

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

    ##                       label            levels                  g1
    ## ""              Total N (%)              <NA>           78 (31.8)
    ## "Age"                   Age Median (Q1 to Q3) 51.0 (39.8 to 62.0)
    ## "Sex\\nFemale"          Sex            Female           32 (41.0)
    ## "Sex\\nMale"           <NA>              Male           46 (59.0)
    ## "LVI\\nAbsent"          LVI            Absent           51 (65.4)
    ## "LVI\\nPresent"        <NA>           Present           27 (34.6)
    ## "PNI\\nAbsent"          PNI            Absent           55 (70.5)
    ## "PNI\\nPresent"        <NA>           Present           23 (29.5)
    ##                                  g2               total         p
    ## ""                       167 (68.2)                 245        NA
    ## "Age"           48.0 (36.5 to 61.0) 49.0 (38.0 to 62.0) 0.2652577
    ## "Sex\\nFemale"            86 (51.5)          118 (48.2) 0.1642699
    ## "Sex\\nMale"              81 (48.5)          127 (51.8)        NA
    ## "LVI\\nAbsent"            90 (53.9)          141 (57.6) 0.1195493
    ## "LVI\\nPresent"           77 (46.1)          104 (42.4)        NA
    ## "PNI\\nAbsent"           107 (64.1)          162 (66.1) 0.3967628
    ## "PNI\\nPresent"           60 (35.9)           83 (33.9)        NA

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
adjusted$gtsummaryTable
```

| Cross Table - Mortality5yr (Publication-ready) |  |  |  |  |  |  |  |
|:---|----|----|:---|:---|:---|----|----|
|  |  |  | Mortality5yr |  |  |  |  |
| Variable |  | N | Alive | Dead | Overall | p | Adjusted p |
| N (%) |  |  | 80 (32%) | 169 (68%) | 249 (100%) |  |  |
| Age | Median (Q1, Q3) | 248 | 51.00 (40.50, 62.00) | 47.50 (36.00, 61.00) | 49.00 (37.50, 62.00) | .216^(a) | .462 |
|  | (Missing) |  | 0 | 1 | 1 |  |  |
| Sex | Female | 248 | 33/79 (42%) | 87/169 (51%) | 120/248 (48%) | .154^(b) | .462 |
|  | Male |  | 46/79 (58%) | 82/169 (49%) | 128/248 (52%) |  |  |
|  | (Missing) |  | 1 | 0 | 1 |  |  |
| LVI | Absent | 248 | 52/80 (65%) | 91/168 (54%) | 143/248 (58%) | .107^(b) | .426 |
|  | Present |  | 28/80 (35%) | 77/168 (46%) | 105/248 (42%) |  |  |
|  | (Missing) |  | 0 | 1 | 1 |  |  |
| PNI | Absent | 248 | 56/79 (71%) | 109/169 (64%) | 165/248 (67%) | .321^(b) | .462 |
|  | Present |  | 23/79 (29%) | 60/169 (36%) | 83/248 (33%) |  |  |
|  | (Missing) |  | 1 | 0 | 1 |  |  |
| *Note.* N is the number of recorded values of the variable in all groups. |  |  |  |  |  |  |  |
| *Note.* Categories show the count, the number of recorded values in the group, and the percentage. |  |  |  |  |  |  |  |
| *Note.* The last column holds the p-values adjusted across all variables of the table by the Holm method. |  |  |  |  |  |  |  |
| ^(a) Wilcoxon rank-sum test |  |  |  |  |  |  |  |
| ^(b) Pearson's chi-square test without continuity correction |  |  |  |  |  |  |  |

The unadjusted p-values are in column **p** and the Holm-adjusted
p-values in column **Adjusted p**.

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
