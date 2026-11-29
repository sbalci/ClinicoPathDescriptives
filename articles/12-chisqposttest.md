# Chi-Square Post-Hoc Tests for Clinicopathological Research

## Introduction

The Chi-Square Post-Hoc Tests module in ClinicoPath provides
comprehensive analysis for identifying specific group differences when
an overall chi-square test of independence shows statistical
significance. This is particularly valuable in clinicopathological
research where researchers need to understand which specific
combinations of categorical variables are driving significant
associations.

### Clinical Motivation

In clinical and pathological research, we often encounter scenarios
where:

- **Treatment response varies by patient characteristics** (e.g., sex,
  age group, tumor stage)
- **Biomarker expression differs across diagnostic categories** (e.g.,
  hormone receptor status by tumor grade)
- **Complications occur differentially across treatment modalities**
  (e.g., surgical complications by surgeon experience level)
- **Survival outcomes vary by multiple pathological features** (e.g.,
  lymph node status by tumor size categories)

When an overall chi-square test indicates a significant association,
post-hoc testing helps identify which specific group comparisons are
driving this significance, while controlling for multiple comparisons.

### When to Use Chi-Square Post-Hoc Tests

Chi-square post-hoc tests are appropriate when:

1.  **Overall chi-square test is significant** (p \< 0.05)
2.  **At least one variable has \>=3 categories** (otherwise, no
    post-hoc testing needed)
3.  **Sample sizes are adequate** (expected frequencies \>=5 in most
    cells)
4.  **Variables are categorical** (nominal or ordinal)
5.  **Observations are independent**

### Package Setup

``` r

library(ClinicoPathDescriptives)
library(dplyr)
```

    ## 
    ## Attaching package: 'dplyr'

    ## The following objects are masked from 'package:stats':
    ## 
    ##     filter, lag

    ## The following objects are masked from 'package:base':
    ## 
    ##     intersect, setdiff, setequal, union

``` r

library(knitr)

# Load the histopathology dataset
data("histopathology")

# Display dataset structure
str(histopathology[, c("Sex", "Race", "Group", "Grade_Level", "LVI", "PNI", "Mortality5yr")])
```

    ## spc_tbl_ [250 × 7] (S3: spec_tbl_df/tbl_df/tbl/data.frame)
    ##  $ Sex         : chr [1:250] "Male" "Female" "Male" "Male" ...
    ##  $ Race        : chr [1:250] "White" "White" "White" "White" ...
    ##  $ Group       : chr [1:250] "Control" "Treatment" "Control" "Treatment" ...
    ##  $ Grade_Level : chr [1:250] "high" "low" "low" "high" ...
    ##  $ LVI         : chr [1:250] "Present" "Absent" "Absent" "Present" ...
    ##  $ PNI         : chr [1:250] "Absent" "Absent" "Absent" "Absent" ...
    ##  $ Mortality5yr: chr [1:250] "Alive" "Dead" "Dead" "Alive" ...
    ##  - attr(*, "spec")=List of 3
    ##   ..$ cols   :List of 38
    ##   .. ..$ ID                  : list()
    ##   .. .. ..- attr(*, "class")= chr [1:2] "collector_double" "collector"
    ##   .. ..$ Name                : list()
    ##   .. .. ..- attr(*, "class")= chr [1:2] "collector_character" "collector"
    ##   .. ..$ Sex                 : list()
    ##   .. .. ..- attr(*, "class")= chr [1:2] "collector_character" "collector"
    ##   .. ..$ Age                 : list()
    ##   .. .. ..- attr(*, "class")= chr [1:2] "collector_double" "collector"
    ##   .. ..$ Race                : list()
    ##   .. .. ..- attr(*, "class")= chr [1:2] "collector_character" "collector"
    ##   .. ..$ PreinvasiveComponent: list()
    ##   .. .. ..- attr(*, "class")= chr [1:2] "collector_character" "collector"
    ##   .. ..$ LVI                 : list()
    ##   .. .. ..- attr(*, "class")= chr [1:2] "collector_character" "collector"
    ##   .. ..$ PNI                 : list()
    ##   .. .. ..- attr(*, "class")= chr [1:2] "collector_character" "collector"
    ##   .. ..$ LastFollowUpDate    : list()
    ##   .. .. ..- attr(*, "class")= chr [1:2] "collector_character" "collector"
    ##   .. ..$ Death               : list()
    ##   .. .. ..- attr(*, "class")= chr [1:2] "collector_character" "collector"
    ##   .. ..$ Group               : list()
    ##   .. .. ..- attr(*, "class")= chr [1:2] "collector_character" "collector"
    ##   .. ..$ Grade               : list()
    ##   .. .. ..- attr(*, "class")= chr [1:2] "collector_double" "collector"
    ##   .. ..$ TStage              : list()
    ##   .. .. ..- attr(*, "class")= chr [1:2] "collector_double" "collector"
    ##   .. ..$ Anti-X-intensity    : list()
    ##   .. .. ..- attr(*, "class")= chr [1:2] "collector_double" "collector"
    ##   .. ..$ Anti-Y-intensity    : list()
    ##   .. .. ..- attr(*, "class")= chr [1:2] "collector_double" "collector"
    ##   .. ..$ LymphNodeMetastasis : list()
    ##   .. .. ..- attr(*, "class")= chr [1:2] "collector_character" "collector"
    ##   .. ..$ Valid               : list()
    ##   .. .. ..- attr(*, "class")= chr [1:2] "collector_character" "collector"
    ##   .. ..$ Smoker              : list()
    ##   .. .. ..- attr(*, "class")= chr [1:2] "collector_character" "collector"
    ##   .. ..$ Grade_Level         : list()
    ##   .. .. ..- attr(*, "class")= chr [1:2] "collector_character" "collector"
    ##   .. ..$ SurgeryDate         : list()
    ##   .. .. ..- attr(*, "class")= chr [1:2] "collector_character" "collector"
    ##   .. ..$ DeathTime           : list()
    ##   .. .. ..- attr(*, "class")= chr [1:2] "collector_character" "collector"
    ##   .. ..$ int                 : list()
    ##   .. .. ..- attr(*, "class")= chr [1:2] "collector_character" "collector"
    ##   .. ..$ OverallTime         : list()
    ##   .. .. ..- attr(*, "class")= chr [1:2] "collector_double" "collector"
    ##   .. ..$ Outcome             : list()
    ##   .. .. ..- attr(*, "class")= chr [1:2] "collector_double" "collector"
    ##   .. ..$ Mortality5yr        : list()
    ##   .. .. ..- attr(*, "class")= chr [1:2] "collector_character" "collector"
    ##   .. ..$ Rater 1             : list()
    ##   .. .. ..- attr(*, "class")= chr [1:2] "collector_double" "collector"
    ##   .. ..$ Rater 2             : list()
    ##   .. .. ..- attr(*, "class")= chr [1:2] "collector_double" "collector"
    ##   .. ..$ Rater 3             : list()
    ##   .. .. ..- attr(*, "class")= chr [1:2] "collector_double" "collector"
    ##   .. ..$ Rater A             : list()
    ##   .. .. ..- attr(*, "class")= chr [1:2] "collector_double" "collector"
    ##   .. ..$ Rater B             : list()
    ##   .. .. ..- attr(*, "class")= chr [1:2] "collector_double" "collector"
    ##   .. ..$ New Test            : list()
    ##   .. .. ..- attr(*, "class")= chr [1:2] "collector_double" "collector"
    ##   .. ..$ Golden Standart     : list()
    ##   .. .. ..- attr(*, "class")= chr [1:2] "collector_double" "collector"
    ##   .. ..$ MeasurementA        : list()
    ##   .. .. ..- attr(*, "class")= chr [1:2] "collector_double" "collector"
    ##   .. ..$ MeasurementB        : list()
    ##   .. .. ..- attr(*, "class")= chr [1:2] "collector_double" "collector"
    ##   .. ..$ Disease Status      : list()
    ##   .. .. ..- attr(*, "class")= chr [1:2] "collector_character" "collector"
    ##   .. ..$ Measurement1        : list()
    ##   .. .. ..- attr(*, "class")= chr [1:2] "collector_double" "collector"
    ##   .. ..$ Measurement2        : list()
    ##   .. .. ..- attr(*, "class")= chr [1:2] "collector_double" "collector"
    ##   .. ..$ Outcome2            : list()
    ##   .. .. ..- attr(*, "class")= chr [1:2] "collector_character" "collector"
    ##   ..$ default: list()
    ##   .. ..- attr(*, "class")= chr [1:2] "collector_guess" "collector"
    ##   ..$ skip   : num 1
    ##   ..- attr(*, "class")= chr "col_spec"

## Basic Chi-Square Post-Hoc Analysis

### Example 1: Treatment Group by Sex

Let’s start with a basic example examining whether treatment group
assignment varies by patient sex.

``` r

# Basic chi-square post-hoc test
chisqposttest(
  data = histopathology,
  rows = "Sex",
  cols = "Group",
  counts = NULL,
  posthoc = "bonferroni",
  sig = 0.05,
  excl = TRUE,
  exp = FALSE,
  plot = FALSE
)
```

## Chi-Square Post-Hoc Tests

### Important Information

```
Warning: Rows with missing values were excluded
2 of 250 rows (0.8%) had a missing value on Sex, Group and were dropped before the contingency table was built, so every result below describes the remaining 248 rows. Missing values are never counted as a category of their own: that would add a row or column and change the degrees of freedom of the test. If the dropped rows may differ systematically from the rest, say so when reporting the association, or analyze missingness explicitly.

Note: Analysis summary
248 observations in a 2 x 2 table; Pearson chi-square without continuity correction, p = 0.988 at alpha = 0.05; no pairwise comparisons (overall test not significant).
```

| Chi-Square Test Results                                |          |     |         |
|:-------------------------------------------------------|---------:|----:|--------:|
| Statistic                                              |    Value |  df | p-value |
| Pearson chi-square (no continuity correction)          | 2.365e-4 |   1 |    .988 |
| *Note.* Computed without Yates' continuity correction. |          |     |         |

[TABLE]

**Post-hoc Testing Not Performed:** The overall chi-square test is not
significant (p = 0.988 ≥ 0.05). This analysis's policy is to run
pairwise comparisons only after a significant overall test. A
non-significant overall result does not establish that all groups are
equivalent or rule out prespecified contrasts with an appropriate
multiple-testing correction.

| Pairwise Comparison Results |  |  |  |  |  |  |  |
|----|----|----|----|----|----|----|----|
| Comparison | Test Method | Chi-Square | p-value | Adj. p-value | Effect Size (Phi/V) | Bootstrap 95% CI (Cramer's V) | Significant |

#### Interpretation

The results show: 1. **Overall Chi-Square Test**: Tests whether there’s
any association between sex and treatment group 2. **Contingency
Table**: Displays observed frequencies for each combination 3.
**Post-Hoc Tests**: If significant, shows pairwise comparisons with
adjusted p-values

### Example 2: Tumor Grade by Lymph Node Status

A more clinically relevant example examining the relationship between
tumor grade and lymph node metastasis:

``` r

# Chi-square post-hoc test with clinical variables
chisqposttest(
  data = histopathology,
  rows = "Grade_Level",
  cols = "LVI",  # Lymphovascular invasion
  counts = NULL,
  posthoc = "fdr",
  sig = 0.05,
  excl = TRUE,
  exp = TRUE,    # Show expected values
  plot = FALSE
)
```

## Chi-Square Post-Hoc Tests

### Important Information

```
Warning: Rows with missing values were excluded
2 of 250 rows (0.8%) had a missing value on Grade_Level, LVI and were dropped before the contingency table was built, so every result below describes the remaining 248 rows. Missing values are never counted as a category of their own: that would add a row or column and change the degrees of freedom of the test. If the dropped rows may differ systematically from the rest, say so when reporting the association, or analyze missingness explicitly.

Note: Analysis summary
248 observations in a 3 x 2 table; Pearson chi-square without continuity correction, p = 0.735 at alpha = 0.05; no pairwise comparisons (overall test not significant).
```

| Chi-Square Test Results                       |        |     |         |
|:----------------------------------------------|-------:|----:|--------:|
| Statistic                                     |  Value |  df | p-value |
| Pearson chi-square (no continuity correction) | 0.6170 |   2 |    .735 |

Values shown as: Observed  
(Expected)

[TABLE]

**Post-hoc Testing Not Performed:** The overall chi-square test is not
significant (p = 0.735 ≥ 0.05). This analysis's policy is to run
pairwise comparisons only after a significant overall test. A
non-significant overall result does not establish that all groups are
equivalent or rule out prespecified contrasts with an appropriate
multiple-testing correction.

| Pairwise Comparison Results |  |  |  |  |  |  |  |
|----|----|----|----|----|----|----|----|
| Comparison | Test Method | Chi-Square | p-value | Adj. p-value | Effect Size (Phi/V) | Bootstrap 95% CI (Cramer's V) | Significant |

#### Clinical Significance

This analysis helps determine: - Whether tumor grade is associated with
lymphovascular invasion - Which specific grade categories show
significant differences - Expected vs. observed frequencies for each
combination

## Multiple Comparison Adjustments

### Understanding Adjustment Methods

When performing multiple pairwise comparisons, we need to adjust
p-values to control the family-wise error rate:

#### Bonferroni Correction

- **Most conservative** approach
- Multiplies each p-value by the number of comparisons
- **Use when**: You want strong control of Type I error

``` r

chisqposttest(
  data = histopathology,
  rows = "Race",
  cols = "Mortality5yr",
  counts = NULL,
  posthoc = "bonferroni",
  sig = 0.05,
  excl = TRUE,
  exp = FALSE,
  plot = FALSE
)
```

## Chi-Square Post-Hoc Tests

**Warning:**

- 57% of cells have expected counts below 5, so the chi-square test
  assumptions are violated. Use Fisher's exact test for more reliable
  results.

### Important Information

```
Warning: Rows with missing values were excluded
2 of 250 rows (0.8%) had a missing value on Race, Mortality5yr and were dropped before the contingency table was built, so every result below describes the remaining 248 rows. Missing values are never counted as a category of their own: that would add a row or column and change the degrees of freedom of the test. If the dropped rows may differ systematically from the rest, say so when reporting the association, or analyze missingness explicitly.

Warning: Expected counts are too low for the chi-square approximation
8 of 14 cells (57%) have an expected count below 5, above the usual 20% limit. The chi-square approximation breaks down in that situation, so the overall p-value above is not dependable. Set 'Statistical test selection' to 'Always Fisher's exact' to replace it with an exact p-value that does not rely on the approximation, or merge categories that are sparse for substantive reasons. Turn on the Assumptions check panel for the per-cell detail.

Note: Analysis summary
248 observations in a 7 x 2 table; Pearson chi-square without continuity correction, p = 0.990 at alpha = 0.05; no pairwise comparisons (overall test not significant).
```

| Chi-Square Test Results                       |        |     |         |
|:----------------------------------------------|-------:|----:|--------:|
| Statistic                                     |  Value |  df | p-value |
| Pearson chi-square (no continuity correction) | 0.8614 |   6 |    .990 |

[TABLE]

**Post-hoc Testing Not Performed:** The overall chi-square test is not
significant (p = 0.99 ≥ 0.05). This analysis's policy is to run pairwise
comparisons only after a significant overall test. A non-significant
overall result does not establish that all groups are equivalent or rule
out prespecified contrasts with an appropriate multiple-testing
correction.

| Pairwise Comparison Results |  |  |  |  |  |  |  |
|----|----|----|----|----|----|----|----|
| Comparison | Test Method | Chi-Square | p-value | Adj. p-value | Effect Size (Phi/V) | Bootstrap 95% CI (Cramer's V) | Significant |

#### False Discovery Rate (FDR)

- **Less conservative** than Bonferroni
- Controls the expected proportion of false discoveries
- **Use when**: You want to balance Type I and Type II errors

``` r

chisqposttest(
  data = histopathology,
  rows = "Race",
  cols = "Mortality5yr",
  counts = NULL,
  posthoc = "fdr",
  sig = 0.05,
  excl = TRUE,
  exp = FALSE,
  plot = FALSE
)
```

## Chi-Square Post-Hoc Tests

**Warning:**

- 57% of cells have expected counts below 5, so the chi-square test
  assumptions are violated. Use Fisher's exact test for more reliable
  results.

### Important Information

```
Warning: Rows with missing values were excluded
2 of 250 rows (0.8%) had a missing value on Race, Mortality5yr and were dropped before the contingency table was built, so every result below describes the remaining 248 rows. Missing values are never counted as a category of their own: that would add a row or column and change the degrees of freedom of the test. If the dropped rows may differ systematically from the rest, say so when reporting the association, or analyze missingness explicitly.

Warning: Expected counts are too low for the chi-square approximation
8 of 14 cells (57%) have an expected count below 5, above the usual 20% limit. The chi-square approximation breaks down in that situation, so the overall p-value above is not dependable. Set 'Statistical test selection' to 'Always Fisher's exact' to replace it with an exact p-value that does not rely on the approximation, or merge categories that are sparse for substantive reasons. Turn on the Assumptions check panel for the per-cell detail.

Note: Analysis summary
248 observations in a 7 x 2 table; Pearson chi-square without continuity correction, p = 0.990 at alpha = 0.05; no pairwise comparisons (overall test not significant).
```

| Chi-Square Test Results                       |        |     |         |
|:----------------------------------------------|-------:|----:|--------:|
| Statistic                                     |  Value |  df | p-value |
| Pearson chi-square (no continuity correction) | 0.8614 |   6 |    .990 |

[TABLE]

**Post-hoc Testing Not Performed:** The overall chi-square test is not
significant (p = 0.99 ≥ 0.05). This analysis's policy is to run pairwise
comparisons only after a significant overall test. A non-significant
overall result does not establish that all groups are equivalent or rule
out prespecified contrasts with an appropriate multiple-testing
correction.

| Pairwise Comparison Results |  |  |  |  |  |  |  |
|----|----|----|----|----|----|----|----|
| Comparison | Test Method | Chi-Square | p-value | Adj. p-value | Effect Size (Phi/V) | Bootstrap 95% CI (Cramer's V) | Significant |

#### Holm Method

- **Step-down procedure**
- More powerful than Bonferroni while maintaining family-wise error
  control
- **Use when**: You want more power than Bonferroni but still strong
  control

``` r

chisqposttest(
  data = histopathology,
  rows = "Race",
  cols = "Mortality5yr",
  counts = NULL,
  posthoc = "holm",
  sig = 0.05,
  excl = TRUE,
  exp = FALSE,
  plot = FALSE
)
```

## Chi-Square Post-Hoc Tests

**Warning:**

- 57% of cells have expected counts below 5, so the chi-square test
  assumptions are violated. Use Fisher's exact test for more reliable
  results.

### Important Information

```
Warning: Rows with missing values were excluded
2 of 250 rows (0.8%) had a missing value on Race, Mortality5yr and were dropped before the contingency table was built, so every result below describes the remaining 248 rows. Missing values are never counted as a category of their own: that would add a row or column and change the degrees of freedom of the test. If the dropped rows may differ systematically from the rest, say so when reporting the association, or analyze missingness explicitly.

Warning: Expected counts are too low for the chi-square approximation
8 of 14 cells (57%) have an expected count below 5, above the usual 20% limit. The chi-square approximation breaks down in that situation, so the overall p-value above is not dependable. Set 'Statistical test selection' to 'Always Fisher's exact' to replace it with an exact p-value that does not rely on the approximation, or merge categories that are sparse for substantive reasons. Turn on the Assumptions check panel for the per-cell detail.

Note: Analysis summary
248 observations in a 7 x 2 table; Pearson chi-square without continuity correction, p = 0.990 at alpha = 0.05; no pairwise comparisons (overall test not significant).
```

| Chi-Square Test Results                       |        |     |         |
|:----------------------------------------------|-------:|----:|--------:|
| Statistic                                     |  Value |  df | p-value |
| Pearson chi-square (no continuity correction) | 0.8614 |   6 |    .990 |

[TABLE]

**Post-hoc Testing Not Performed:** The overall chi-square test is not
significant (p = 0.99 ≥ 0.05). This analysis's policy is to run pairwise
comparisons only after a significant overall test. A non-significant
overall result does not establish that all groups are equivalent or rule
out prespecified contrasts with an appropriate multiple-testing
correction.

| Pairwise Comparison Results |  |  |  |  |  |  |  |
|----|----|----|----|----|----|----|----|
| Comparison | Test Method | Chi-Square | p-value | Adj. p-value | Effect Size (Phi/V) | Bootstrap 95% CI (Cramer's V) | Significant |

### Comparison of Adjustment Methods

``` r

# Create a comparison table of different methods
adjustment_methods <- c("bonferroni", "holm", "fdr", "none")

# Note: In practice, you would run these analyses and compare results
# This is a conceptual example of how different methods affect conclusions

cat("Adjustment Method Comparison:\n")
```

    ## Adjustment Method Comparison:

``` r

cat("- Bonferroni: Most conservative, lowest power\n")
```

    ## - Bonferroni: Most conservative, lowest power

``` r

cat("- Holm: Good balance of Type I error control and power\n") 
```

    ## - Holm: Good balance of Type I error control and power

``` r

cat("- FDR: Higher power, controls false discovery rate\n")
```

    ## - FDR: Higher power, controls false discovery rate

``` r

cat("- None: Highest power, no multiple comparison adjustment\n")
```

    ## - None: Highest power, no multiple comparison adjustment

## Advanced Features

### Including Expected Values

Expected values help assess the magnitude of deviations from
independence:

``` r

chisqposttest(
  data = histopathology,
  rows = "PNI",  # Perineural invasion
  cols = "Grade_Level",
  counts = NULL,
  posthoc = "fdr",
  sig = 0.05,
  excl = TRUE,
  exp = TRUE,     # Show expected values
  plot = FALSE
)
```

## Chi-Square Post-Hoc Tests

### Important Information

```
Warning: Rows with missing values were excluded
2 of 250 rows (0.8%) had a missing value on PNI, Grade_Level and were dropped before the contingency table was built, so every result below describes the remaining 248 rows. Missing values are never counted as a category of their own: that would add a row or column and change the degrees of freedom of the test. If the dropped rows may differ systematically from the rest, say so when reporting the association, or analyze missingness explicitly.

Note: Analysis summary
248 observations in a 2 x 3 table; Pearson chi-square without continuity correction, p = 0.575 at alpha = 0.05; no pairwise comparisons (overall test not significant).
```

| Chi-Square Test Results                       |       |     |         |
|:----------------------------------------------|------:|----:|--------:|
| Statistic                                     | Value |  df | p-value |
| Pearson chi-square (no continuity correction) | 1.107 |   2 |    .575 |

Values shown as: Observed  
(Expected)

[TABLE]

**Post-hoc Testing Not Performed:** The overall chi-square test is not
significant (p = 0.575 ≥ 0.05). This analysis's policy is to run
pairwise comparisons only after a significant overall test. A
non-significant overall result does not establish that all groups are
equivalent or rule out prespecified contrasts with an appropriate
multiple-testing correction.

| Pairwise Comparison Results |  |  |  |  |  |  |  |
|----|----|----|----|----|----|----|----|
| Comparison | Test Method | Chi-Square | p-value | Adj. p-value | Effect Size (Phi/V) | Bootstrap 95% CI (Cramer's V) | Significant |

#### Interpreting Expected Values

- **Large deviations** indicate strong associations
- **Values in parentheses** are expected frequencies under independence
- **Observed \>\> Expected**: Positive association
- **Observed \<\< Expected**: Negative association

### Standardized Residuals Plot

Two separate options control residuals output:

- `plot` (default `FALSE`) draws the standardized residual heatmap.
- `showResiduals` (default `FALSE`) adds the residuals analysis tables.
- `residualsCutoff` (default `2`) sets the \|residual\| threshold
  flagged as a notable contribution to the chi-square statistic.

``` r

chisqposttest(
  data = histopathology,
  rows = "Grade_Level",
  cols = "LVI",
  counts = NULL,
  posthoc = "fdr",
  sig = 0.05,
  excl = TRUE,
  exp = FALSE,
  plot = TRUE,            # Generate residuals plot
  showResiduals = TRUE,   # Add residuals analysis tables
  residualsCutoff = 2
)
```

#### Plot Interpretation

When the residual plot is enabled: - **Blue cells**: Negative residuals
(observed \< expected) - **Red cells**: Positive residuals (observed \>
expected) - **Intensity**: Magnitude of standardized residuals -
**\|residual\| \> 2**: Suggests significant contribution to chi-square

## Clinical Examples and Case Studies

### Case Study 1: Biomarker Expression by Tumor Stage

Investigating whether a biomarker’s expression varies across tumor
stages:

``` r

# Create a more realistic clinical scenario
# Using Grade and TStage as proxies for biomarker expression levels

# First, let's create meaningful categories
histopathology_clinical <- histopathology %>%
  mutate(
    TStage_Category = case_when(
      TStage <= 1 ~ "Early (T1)",
      TStage == 2 ~ "Intermediate (T2)", 
      TStage >= 3 ~ "Advanced (T3-T4)"
    ),
    Grade_Category = case_when(
      Grade == 1 ~ "Well Differentiated",
      Grade == 2 ~ "Moderately Differentiated",
      Grade == 3 ~ "Poorly Differentiated"
    )
  )

# Analyze the relationship
chisqposttest(
  data = histopathology_clinical,
  rows = "TStage_Category",
  cols = "Grade_Category",
  counts = NULL,
  posthoc = "fdr",
  sig = 0.05,
  excl = TRUE,
  exp = TRUE,
  plot = FALSE   # set TRUE for the residual heatmap
)
```

## Chi-Square Post-Hoc Tests

### Important Information

```
Warning: Rows with missing values were excluded
2 of 250 rows (0.8%) had a missing value on TStage_Category, Grade_Category and were dropped before the contingency table was built, so every result below describes the remaining 248 rows. Missing values are never counted as a category of their own: that would add a row or column and change the degrees of freedom of the test. If the dropped rows may differ systematically from the rest, say so when reporting the association, or analyze missingness explicitly.

Note: Analysis summary
248 observations in a 3 x 3 table; Pearson chi-square without continuity correction, p = 0.403 at alpha = 0.05; no pairwise comparisons (overall test not significant).
```

| Chi-Square Test Results                       |       |     |         |
|:----------------------------------------------|------:|----:|--------:|
| Statistic                                     | Value |  df | p-value |
| Pearson chi-square (no continuity correction) | 4.024 |   4 |    .403 |

Values shown as: Observed  
(Expected)

[TABLE]

**Post-hoc Testing Not Performed:** The overall chi-square test is not
significant (p = 0.403 ≥ 0.05). This analysis's policy is to run
pairwise comparisons only after a significant overall test. A
non-significant overall result does not establish that all groups are
equivalent or rule out prespecified contrasts with an appropriate
multiple-testing correction.

| Pairwise Comparison Results |  |  |  |  |  |  |  |
|----|----|----|----|----|----|----|----|
| Comparison | Test Method | Chi-Square | p-value | Adj. p-value | Effect Size (Phi/V) | Bootstrap 95% CI (Cramer's V) | Significant |

#### Clinical Interpretation

This analysis reveals: - Whether tumor stage and grade are associated
(overall chi-square) - Which specific stage-grade combinations are
over/under-represented - Clinical implications for prognosis and
treatment planning

### Case Study 2: Treatment Response by Patient Characteristics

Examining treatment efficacy across patient subgroups:

``` r

# Analyze treatment response by patient demographics
chisqposttest(
  data = histopathology,
  rows = "Group",        # Treatment vs Control
  cols = "Mortality5yr", # 5-year mortality outcome
  counts = NULL,
  posthoc = "bonferroni",
  sig = 0.05,
  excl = TRUE,
  exp = TRUE,
  plot = FALSE   # set TRUE for the residual heatmap
)
```

## Chi-Square Post-Hoc Tests

### Important Information

```
Warning: Rows with missing values were excluded
2 of 250 rows (0.8%) had a missing value on Group, Mortality5yr and were dropped before the contingency table was built, so every result below describes the remaining 248 rows. Missing values are never counted as a category of their own: that would add a row or column and change the degrees of freedom of the test. If the dropped rows may differ systematically from the rest, say so when reporting the association, or analyze missingness explicitly.

Note: Analysis summary
248 observations in a 2 x 2 table; Pearson chi-square without continuity correction, p = 0.805 at alpha = 0.05; no pairwise comparisons (overall test not significant).
```

| Chi-Square Test Results                                |         |     |         |
|:-------------------------------------------------------|--------:|----:|--------:|
| Statistic                                              |   Value |  df | p-value |
| Pearson chi-square (no continuity correction)          | 0.06126 |   1 |    .805 |
| *Note.* Computed without Yates' continuity correction. |         |     |         |

Values shown as: Observed  
(Expected)

[TABLE]

**Post-hoc Testing Not Performed:** The overall chi-square test is not
significant (p = 0.805 ≥ 0.05). This analysis's policy is to run
pairwise comparisons only after a significant overall test. A
non-significant overall result does not establish that all groups are
equivalent or rule out prespecified contrasts with an appropriate
multiple-testing correction.

| Pairwise Comparison Results |  |  |  |  |  |  |  |
|----|----|----|----|----|----|----|----|
| Comparison | Test Method | Chi-Square | p-value | Adj. p-value | Effect Size (Phi/V) | Bootstrap 95% CI (Cramer's V) | Significant |

#### Clinical Implications

Results help determine: - Overall treatment effectiveness - Whether
treatment benefits are consistent across patient groups - Need for
personalized treatment strategies

### Case Study 3: Pathological Features Association

Investigating relationships between multiple pathological features:

``` r

# Multiple pathological features analysis
chisqposttest(
  data = histopathology,
  rows = "LVI",          # Lymphovascular invasion
  cols = "PNI",          # Perineural invasion
  counts = NULL,
  posthoc = "holm",
  sig = 0.05,
  excl = TRUE,
  exp = TRUE,
  plot = FALSE   # set TRUE for the residual heatmap
)
```

## Chi-Square Post-Hoc Tests

### Important Information

```
Warning: Rows with missing values were excluded
2 of 250 rows (0.8%) had a missing value on LVI, PNI and were dropped before the contingency table was built, so every result below describes the remaining 248 rows. Missing values are never counted as a category of their own: that would add a row or column and change the degrees of freedom of the test. If the dropped rows may differ systematically from the rest, say so when reporting the association, or analyze missingness explicitly.

Note: Analysis summary
248 observations in a 2 x 2 table; Pearson chi-square without continuity correction, p = 0.678 at alpha = 0.05; no pairwise comparisons (overall test not significant).
```

| Chi-Square Test Results                                |        |     |         |
|:-------------------------------------------------------|-------:|----:|--------:|
| Statistic                                              |  Value |  df | p-value |
| Pearson chi-square (no continuity correction)          | 0.1719 |   1 |    .678 |
| *Note.* Computed without Yates' continuity correction. |        |     |         |

Values shown as: Observed  
(Expected)

[TABLE]

**Post-hoc Testing Not Performed:** The overall chi-square test is not
significant (p = 0.678 ≥ 0.05). This analysis's policy is to run
pairwise comparisons only after a significant overall test. A
non-significant overall result does not establish that all groups are
equivalent or rule out prespecified contrasts with an appropriate
multiple-testing correction.

| Pairwise Comparison Results |  |  |  |  |  |  |  |
|----|----|----|----|----|----|----|----|
| Comparison | Test Method | Chi-Square | p-value | Adj. p-value | Effect Size (Phi/V) | Bootstrap 95% CI (Cramer's V) | Significant |

## Handling Missing Data

### Strategies for Missing Data

``` r

# Create dataset with missing values for demonstration
demo_data <- histopathology[1:100, ]
demo_data$Sex[sample(1:100, 10)] <- NA
demo_data$Group[sample(1:100, 8)] <- NA

# Analysis excluding missing data
cat("Analysis excluding missing data:\n")
```

    ## Analysis excluding missing data:

``` r

chisqposttest(
  data = demo_data,
  rows = "Sex",
  cols = "Group",
  counts = NULL,
  posthoc = "fdr",
  sig = 0.05,
  excl = TRUE,    # Exclude missing values
  exp = FALSE,
  plot = FALSE
)
```

## Chi-Square Post-Hoc Tests

### Important Information

```
Warning: Rows with missing values were excluded
20 of 100 rows (20.0%) had a missing value on Sex, Group and were dropped before the contingency table was built, so every result below describes the remaining 80 rows. Missing values are never counted as a category of their own: that would add a row or column and change the degrees of freedom of the test. If the dropped rows may differ systematically from the rest, say so when reporting the association, or analyze missingness explicitly.

Note: Analysis summary
80 observations in a 2 x 2 table; Pearson chi-square without continuity correction, p = 0.875 at alpha = 0.05; no pairwise comparisons (overall test not significant).
```

| Chi-Square Test Results                                |         |     |         |
|:-------------------------------------------------------|--------:|----:|--------:|
| Statistic                                              |   Value |  df | p-value |
| Pearson chi-square (no continuity correction)          | 0.02489 |   1 |    .875 |
| *Note.* Computed without Yates' continuity correction. |         |     |         |

[TABLE]

**Post-hoc Testing Not Performed:** The overall chi-square test is not
significant (p = 0.875 ≥ 0.05). This analysis's policy is to run
pairwise comparisons only after a significant overall test. A
non-significant overall result does not establish that all groups are
equivalent or rule out prespecified contrasts with an appropriate
multiple-testing correction.

| Pairwise Comparison Results |  |  |  |  |  |  |  |
|----|----|----|----|----|----|----|----|
| Comparison | Test Method | Chi-Square | p-value | Adj. p-value | Effect Size (Phi/V) | Bootstrap 95% CI (Cramer's V) | Significant |

``` r

# Analysis including missing data as category
cat("\nAnalysis including missing data:\n")
```

    ## 
    ## Analysis including missing data:

``` r

chisqposttest(
  data = demo_data,
  rows = "Sex",
  cols = "Group",
  counts = NULL,
  posthoc = "fdr",
  sig = 0.05,
  excl = FALSE,   # Include missing values
  exp = FALSE,
  plot = FALSE
)
```

## Chi-Square Post-Hoc Tests

### Important Information

```
Warning: Rows with missing values were excluded
20 of 100 rows (20.0%) had a missing value on Sex, Group and were dropped before the contingency table was built, so every result below describes the remaining 80 rows. Missing values are never counted as a category of their own: that would add a row or column and change the degrees of freedom of the test. If the dropped rows may differ systematically from the rest, say so when reporting the association, or analyze missingness explicitly.

Warning: The 'Exclude missing values' box has no effect
Rows with a missing value on the row, column or counts variable are always excluded before the contingency table is built, whether or not this box is ticked. Counting missing values as a category of their own would add a row or a column to the table and change the degrees of freedom of the chi-square test.

Note: Analysis summary
80 observations in a 2 x 2 table; Pearson chi-square without continuity correction, p = 0.875 at alpha = 0.05; no pairwise comparisons (overall test not significant).
```

| Chi-Square Test Results                                |         |     |         |
|:-------------------------------------------------------|--------:|----:|--------:|
| Statistic                                              |   Value |  df | p-value |
| Pearson chi-square (no continuity correction)          | 0.02489 |   1 |    .875 |
| *Note.* Computed without Yates' continuity correction. |         |     |         |

[TABLE]

**Post-hoc Testing Not Performed:** The overall chi-square test is not
significant (p = 0.875 ≥ 0.05). This analysis's policy is to run
pairwise comparisons only after a significant overall test. A
non-significant overall result does not establish that all groups are
equivalent or rule out prespecified contrasts with an appropriate
multiple-testing correction.

| Pairwise Comparison Results |  |  |  |  |  |  |  |
|----|----|----|----|----|----|----|----|
| Comparison | Test Method | Chi-Square | p-value | Adj. p-value | Effect Size (Phi/V) | Bootstrap 95% CI (Cramer's V) | Significant |

#### Recommendations for Missing Data

1.  **Exclude missing data** when missingness is random
2.  **Include as category** when missingness might be informative
3.  **Consider imputation** for systematic missingness patterns
4.  **Report missing data patterns** in your analysis

## Best Practices and Guidelines

### Statistical Considerations

#### Sample Size Requirements

- **Expected frequencies**: \>=5 in at least 80% of cells
- **Minimum cell frequency**: \>=1 in all cells
- **Large samples**: More stable results and better power

#### Effect Size Interpretation

- **Cramér’s V**: Measure of association strength
  - 0.1 = small effect
  - 0.3 = medium effect  
  - 0.5 = large effect

### Clinical Reporting Guidelines

#### Essential Elements to Report

1.  **Overall chi-square results**: χ², df, p-value
2.  **Sample sizes**: For each group and overall
3.  **Adjustment method**: Justification for choice
4.  **Significant comparisons**: With adjusted p-values
5.  **Effect sizes**: Clinical meaningfulness
6.  **Missing data handling**: Exclusions and rationale

#### Example Results Section

``` r

cat("Sample Results Reporting:\n\n")
```

    ## Sample Results Reporting:

``` r

cat("The overall chi-square test revealed a significant association between\n")
```

    ## The overall chi-square test revealed a significant association between

``` r

cat("tumor grade and lymphovascular invasion (χ² = X.XX, df = X, p < 0.05).\n")
```

    ## tumor grade and lymphovascular invasion (χ² = X.XX, df = X, p < 0.05).

``` r

cat("Post-hoc pairwise comparisons using FDR adjustment showed that\n") 
```

    ## Post-hoc pairwise comparisons using FDR adjustment showed that

``` r

cat("poorly differentiated tumors had significantly higher rates of\n")
```

    ## poorly differentiated tumors had significantly higher rates of

``` r

cat("lymphovascular invasion compared to well differentiated tumors\n")
```

    ## lymphovascular invasion compared to well differentiated tumors

``` r

cat("(adjusted p = 0.XXX). No other pairwise comparisons reached statistical\n")
```

    ## (adjusted p = 0.XXX). No other pairwise comparisons reached statistical

``` r

cat("significance after multiple comparison adjustment.\n")
```

    ## significance after multiple comparison adjustment.

## Advanced Applications

### Integration with Other Analyses

#### Combining with Survival Analysis

``` r

# Chi-square post-hoc can inform survival analysis stratification
cat("Use chi-square post-hoc results to:\n")
```

    ## Use chi-square post-hoc results to:

``` r

cat("1. Identify meaningful subgroups for survival analysis\n")
```

    ## 1. Identify meaningful subgroups for survival analysis

``` r

cat("2. Determine appropriate stratification variables\n") 
```

    ## 2. Determine appropriate stratification variables

``` r

cat("3. Guide covariate selection in Cox models\n")
```

    ## 3. Guide covariate selection in Cox models

#### Biomarker Research Applications

``` r

cat("Common biomarker research applications:\n")
```

    ## Common biomarker research applications:

``` r

cat("• Expression levels by tumor characteristics\n")
```

    ## • Expression levels by tumor characteristics

``` r

cat("• Mutation status by histological features\n")
```

    ## • Mutation status by histological features

``` r

cat("• Treatment response by biomarker profiles\n")
```

    ## • Treatment response by biomarker profiles

``` r

cat("• Progression patterns by molecular subtypes\n")
```

    ## • Progression patterns by molecular subtypes

### Quality Control and Validation

#### Assumption Checking

``` r

cat("Key assumptions to verify:\n")
```

    ## Key assumptions to verify:

``` r

cat("1. Independence of observations\n")
```

    ## 1. Independence of observations

``` r

cat("2. Adequate expected frequencies\n")
```

    ## 2. Adequate expected frequencies

``` r

cat("3. Appropriate variable coding\n")
```

    ## 3. Appropriate variable coding

``` r

cat("4. Random sampling from population\n")
```

    ## 4. Random sampling from population

#### Sensitivity Analyses

``` r

cat("Consider sensitivity analyses:\n")
```

    ## Consider sensitivity analyses:

``` r

cat("• Different significance thresholds\n")
```

    ## • Different significance thresholds

``` r

cat("• Alternative adjustment methods\n")
```

    ## • Alternative adjustment methods

``` r

cat("• Missing data handling approaches\n")
```

    ## • Missing data handling approaches

``` r

cat("• Subgroup analyses by key variables\n")
```

    ## • Subgroup analyses by key variables

## Conclusion

Chi-square post-hoc testing is a powerful tool for identifying specific
patterns of association in categorical data. Key takeaways for
clinicopathological research:

1.  **Use post-hoc tests** only when overall chi-square is significant
2.  **Choose adjustment methods** based on your research priorities
3.  **Report effect sizes** alongside statistical significance
4.  **Consider clinical context** when interpreting results
5.  **Validate findings** in independent datasets when possible

The ClinicoPath chi-square post-hoc module provides comprehensive
functionality for these analyses, supporting rigorous statistical
practices in clinical and pathological research.

### References

- Agresti, A. (2018). *An Introduction to Categorical Data Analysis*.
  3rd Edition.
- Benjamini, Y., & Hochberg, Y. (1995). Controlling the false discovery
  rate. *Journal of the Royal Statistical Society*, 57(1), 289-300.
- Holm, S. (1979). A simple sequentially rejective multiple test
  procedure. *Scandinavian Journal of Statistics*, 6(2), 65-70.
- Cramér, H. (1946). *Mathematical Methods of Statistics*. Princeton
  University Press.

------------------------------------------------------------------------

*This vignette was created for the ClinicoPath jamovi module. For more
information and updates, visit
<https://github.com/sbalci/ClinicoPathJamoviModule>.*
