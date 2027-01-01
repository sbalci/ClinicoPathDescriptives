# Summary of Categorical Variables and Missing Results

## Which cases form the denominator?

Open `reportcat_test.omv` in jamovi. Choose **Exploration \> ClinicoPath
Descriptives \> Summary of Categorical Variables**. Start with `sex`,
`stage`, `grade` and `biomarker_optional` in **Variables**. The analysis
summarizes each variable independently and shows the **Category
Frequencies** table. Use **Cross Tables** for comparisons by group.

``` r

library(ClinicoPathDescriptives)
data("reportcat_test", package = "ClinicoPathDescriptives")

summary_cat <- reportcat(
  data = reportcat_test,
  vars = c("sex", "stage", "grade", "biomarker_optional")
)
counts <- summary_cat$frequencies$asDF
counts[counts$variable == "biomarker_optional", ]
```

    ##              variable   level rows validPercent totalPercent
    ## 10 biomarker_optional  Normal   58    0.4833333   0.19333333
    ## 11 biomarker_optional    High   40    0.3333333   0.13333333
    ## 12 biomarker_optional     Low   22    0.1833333   0.07333333
    ## 13 biomarker_optional Missing  180           NA   0.60000000

In this teaching dataset 120 of 300 records have a biomarker result.
Forty results carry the label *High*. The **Category Frequencies** table
answers two different questions.

| Question | Denominator | Result |
|----|----|----|
| What proportion of recorded results were High? | 120 valid results | 40/120 = 33.3% |
| What proportion of all records had a documented High result? | 300 records | 40/300 = 13.3% |
| What proportion lacked a result? | 300 records | 180/300 = 60.0% |

The R columns `validPercent` and `totalPercent` store proportions from 0
to 1. The missing row has no valid percentage. State the denominator
whenever you quote a percentage. If testing was selective, the observed
proportion among tested cases may give a biased picture of the full
cohort. Avoid assigning an unrecorded result to a negative or normal
category.

## Check labels and category order

``` r

counts[counts$variable == "stage", ]
```

    ##   variable level rows validPercent totalPercent
    ## 3    stage     I   77    0.2566667    0.2566667
    ## 4    stage    II  109    0.3633333    0.3633333
    ## 5    stage   III   76    0.2533333    0.2533333
    ## 6    stage    IV   38    0.1266667    0.1266667

Ordinal variables retain their declared order. Nominal variables are
shown by decreasing frequency, with declared level order breaking ties.
Check the measurement type and order before interpreting stage or grade.
The native table lists up to 100 levels per variable. When a note
reports omitted levels, the denominators still include them. The
displayed percentages can then sum to less than 100%. Check the note for
each selected variable and leave identifiers out.

Blank or whitespace-only values count as missing. Literal labels such as
`"NA"`, `"Missing"` and `"Unknown"` remain categories unless you define
them as missing in the data. Decide this from the codebook. For example,
*Not tested* and *Test failed* may represent different steps in a
laboratory workflow. Keep them distinct if the aim is to describe why
results are unavailable.

``` r

audit <- data.frame(result = factor(c(
  "Positive", "Negative", "Not tested", "Missing", " ", "\u00a0", "\u202f", NA
)))
reportcat(data = audit, vars = "result")$frequencies$asDF
```

    ##   variable        level rows validPercent totalPercent
    ## 1   result      Missing    1         0.25        0.125
    ## 2   result     Negative    1         0.25        0.125
    ## 3   result   Not tested    1         0.25        0.125
    ## 4   result     Positive    1         0.25        0.125
    ## 5   result Missing (NA)    4           NA        0.500

Here an ordinary space, a nonbreaking space, a narrow nonbreaking space
and an actual missing entry give four missing rows out of eight. The
recorded label *Missing* has its own count. *Positive* accounts for 1/4
of the recorded results and 1/8 of all rows. To compare these counts
with **Simple frequency tables** in Table One, first recode blank
strings as missing in the source data. That style keeps recorded blanks
as categories.

Text output is optional. The box **Additional Outputs** holds six
checkboxes, all off by default. Warnings about missing values, small
categories and blank entries appear above the results whether or not a
box is ticked.

| Checkbox                         | R argument            | R result          |
|----------------------------------|-----------------------|-------------------|
| **Variable summaries**           | `showSummaries`       | `text`            |
| **Clinical interpretation**      | `showInterpretation`  | `clinicalSummary` |
| **Report sentences**             | `showReportSentences` | `reportSentences` |
| **Data quality and assumptions** | `showAssumptions`     | `assumptions`     |
| **Styled table**                 | `styledTable`         | `text1`           |
| **About this analysis**          | `showAbout`           | `aboutAnalysis`   |

``` r

sentences <- reportcat(
  data = reportcat_test, vars = "biomarker_optional",
  showReportSentences = TRUE
)
cat(sentences$reportSentences$content)
```

##### Report Sentences

For biomarker_optional, the most common category was ‘Normal’ (n = 58 of
120 valid cases, 48.3%). Missing data: 180 of 300 cases (60.0%).

Copy these sentences directly into clinical reports or manuscripts.
Point proportions are shown without confidence intervals.

Without its option a result is empty.

## Interpret weighted summaries

With dataset weights off, one row contributes one observation. Multiple
specimens from one patient can make specimen frequencies differ from
patient frequencies. Define the reporting unit before summarizing.

With dataset weights active, **Contributing rows** counts rows with
positive weight. **Weight total** sums their weights, including
fractions. Percentages use the valid weight or total weight for the
variable. Missing weights count as zero. A category or missing result
observed only on zero-weight rows can disappear from the weighted
description.

For a raw completeness check, switch weights off and repeat the summary.
Check the report sentences against both the contributing rows and the
weight totals. Report the weighting scheme explicitly. A weighted
percentage alone cannot supply a survey design, an independent patient
count or an appropriate standard error.
