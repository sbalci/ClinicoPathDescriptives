# Multi-Variable Visual Quality

This analysis provides multi-variable data quality assessment including
missing value summaries and Little's MCAR test, row-level and
value-level duplicate detection, constant-variable and outlier
screening, complete-case completeness reporting, and visual data quality
plots.

## Usage

``` r
dataquality(
  data,
  vars = NULL,
  check_duplicates = FALSE,
  check_missing = FALSE,
  row_level_duplicates = FALSE,
  plot_data_overview = FALSE,
  plot_missing_patterns = FALSE,
  plot_data_types = FALSE,
  missing_threshold_visual = 10,
  showSummary = TRUE,
  showRecommendations = TRUE,
  showExplanations = FALSE
)
```

## Arguments

- data:

  The data as a data frame.

- vars:

  Variables to assess for data quality. In the jamovi interface, leaving
  this empty shows the welcome panel; R callers must supply at least one
  variable name (the analysis does not fall back to the whole dataset).
  Empty and whitespace-only text or factor labels count as missing. The
  literal label "NA" remains an observed category.

- check_duplicates:

  If TRUE, analyzes repeated values within each variable or matching
  rows across the selected columns. Verify the study key and unit of
  observation before treating matches as duplicate records.

- check_missing:

  If TRUE, reports missing value statistics and patterns. Little's MCAR
  test uses varying numeric columns only. The test is withheld when the
  missingness patterns exceed the supported integer range.

- row_level_duplicates:

  Granularity of the duplicate check. If TRUE, checks for duplicate rows
  across all selected variables (requires at least two variables). If
  FALSE, checks for duplicate values within each variable separately.
  Has no effect unless check_duplicates is TRUE.

- plot_data_overview:

  Show data overview visualization displaying variable types and missing
  values.

- plot_missing_patterns:

  Show missing value patterns visualization.

- plot_data_types:

  Show data type detection and validation visualization.

- missing_threshold_visual:

  Percentage of missing values above which a variable is flagged in the
  missing-value analysis, the plain-language summary and the Recommended
  Actions panel, and quoted in the missing-patterns plot subtitle.

- showSummary:

  If TRUE, displays a concise plain-language summary of quality issues
  and overall assessment.

- showRecommendations:

  If TRUE, provides specific recommendations for addressing identified
  quality issues.

- showExplanations:

  If TRUE, includes explanations of quality metrics and statistical
  tests used in the analysis.

## Value

A results object containing:

|                               |     |     |     |     |          |
|-------------------------------|-----|-----|-----|-----|----------|
| `results$todo`                |     |     |     |     | a html   |
| `results$qualitySummary`      |     |     |     |     | a table  |
| `results$visualOverview`      |     |     |     |     | a table  |
| `results$visualCounts`        |     |     |     |     | a table  |
| `results$text`                |     |     |     |     | a html   |
| `results$summary`             |     |     |     |     | a html   |
| `results$recommendations`     |     |     |     |     | a html   |
| `results$explanations`        |     |     |     |     | a html   |
| `results$plotDataOverview`    |     |     |     |     | an image |
| `results$plotMissingPatterns` |     |     |     |     | an image |
| `results$plotDataTypes`       |     |     |     |     | an image |

Tables can be converted to data frames with `asDF` or
[`as.data.frame`](https://rdrr.io/r/base/as.data.frame.html). For
example:

`results$qualitySummary$asDF`

`as.data.frame(results$qualitySummary)`

## Examples

``` r
data('histopathology', package = 'ClinicoPathDescriptives')

dataquality(
    data = histopathology,
    vars = c('Age', 'Sex', 'Grade'),
    check_missing = TRUE,
    check_duplicates = TRUE,
    row_level_duplicates = TRUE
)
#> 
#>  MULTI-VARIABLE VISUAL QUALITY
#> 
#> character(0)
#> 
#>  Variable Quality Summary                                                                                                            
#>  ─────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────── 
#>    Variable    Type         Rows    Missing    %Missing    Unique    %Duplicates    Constant    High card    Outliers    %Outliers   
#>  ─────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────── 
#>    Age         numeric       250          1      0.40 %        49        80.32 %    No          No                  0       0.00 %   
#>    Sex         character     250          1      0.40 %         2        99.20 %    No          No                                   
#>    Grade       numeric       250          1      0.40 %         3        98.80 %    No          No                  0       0.00 %   
#>  ─────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────── 
#>    Note. The Rows column counts every row, including those with a missing value; %Duplicates and %Outliers are percentages of
#>    the non-missing values. Empty and whitespace-only labels count as missing. The literal label 'NA' counts as an observed
#>    value. Numeric NA and NaN count as the same missing value when comparing rows. Flags: constant (zero-variance) variables,
#>    high cardinality (many unique values), and IQR-based outlier counts for numeric variables. The constant flag identifies
#>    variables with no variation at all; it does not screen for the broader near-zero variance case (very low but non-zero
#>    variation), for which caret::nearZeroVar() is the appropriate tool. The high-cardinality flag is applied to categorical and
#>    text variables only (>50 unique values and >50% of non-missing observations); numeric, date/time, and logical variables are
#>    deliberately not flagged. A high %Duplicates is expected for categorical variables with few levels. Repeated identifiers may
#>    represent legitimate visits or specimens. Read %Outliers rather than the raw count: under Tukey's 1.5×IQR rule (computed with
#>    Hyndman-Fan type-7 quartiles, which can differ from boxplot hinges in small samples), the asymptotic Normal outside rate is
#>    0.698% (n -> Inf), whereas finite Normal samples have higher expected rates (~2% at n=30 and ~3.5% at n=11; Hoaglin, Iglewicz
#>    & Tukey, 1986). The rule is not applied to variables with 10 or fewer non-missing values, and the >5% summary warning
#>    requires at least 2 flagged values and IQR > 0.
#> 
#> 
#>  Missing Value Analysis
#> 
#>  Age: Missing: 1/250 (0.4%)
#>  Sex: Missing: 1/250 (0.4%)
#>  Grade: Missing: 1/250 (0.4%)
#>  Case-level missing: median 0.0, mean 0.0, max 1 (of 3 vars)
#>  Little's MCAR test (naniar): chi-square = 2.95, df = 2, p = 0.2287,
#>  missing patterns = 3. The test does not reject the MCAR assumption,
#>  but this does not prove that the data are MCAR. Test N = 250 of 250
#>  rows with at least one observed value among eligible numeric
#>  variables. Computed on numeric variables only (2: Age, Grade);
#>  missingness in non-numeric variables (1) was not tested. Little's test
#>  assumes multivariate normality within missing-data patterns (using MLE
#>  covariance in naniar, which differs by factor n/(n-1) from SPSS MVA in
#>  small samples) and has little power when patterns contain few cases.
#> 
#>  Duplicate Row Analysis
#> 
#>  Total rows: 250
#>  Unique rows: 168
#>  Duplicate rows: 82 (32.8%)
#>  *Top duplicated patterns (first 5):*
#>  50||Female||3 (n=4)
#>  63||Female||2 (n=4)
#>  49||Male||3 (n=4)
#>  36||Female||2 (n=3)
#>  65||Male||1 (n=3)
#> 
#>  Data Completeness
#> 
#>  Complete cases: 247/250 (98.8%)
#> 
#>  <div style='background-color: rgba(33, 159, 43, 0.1); padding: 20px;
#>  border-radius: 8px; border-left: 5px solid #4caf50; color:
#>  inherit;'><h3 style='color: inherit; margin-top: 0;'>Plain-Language
#>  Summary
#> 
#>  <div style='background-color: rgba(127, 127, 127, 0.08); color:
#>  inherit; padding: 15px; border-radius: 5px; margin-bottom: 15px;'><p
#>  style='font-size: 1.1em; line-height: 1.6;'>Analyzed 3 variables from
#>  250 observations.
#> 
#>  <h4 style='color: inherit; margin-top: 15px;'>Key Findings:
#> 
#>  <ul style='line-height: 1.8;'>Missing Data: 0 variables exceed 10%
#>  missing thresholdLittle's test does not reject the MCAR assumption for
#>  the numeric variables tested. This does not establish MCAR.Duplicates:
#>  82 duplicate rows detected - review for data entry errors, valid
#>  repetitions, or shared missingness patternsSample Size: The data have
#>  250 rows (complete cases: 247; minimum non-missing per variable: 249).
#>  This is a larger row count; statistical power and model feasibility
#>  still depend on outcome event counts, predictors, and independent
#>  patients. The count is of rows: if multiple cores, slides, or visits
#>  exist per patient, the effective sample size is the number of
#>  independent patients.<div style='background-color: rgba(138, 155, 172,
#>  0.06); color: inherit; padding: 15px; border-radius: 5px; border-left:
#>  4px solid #8a9bac;'><p style='margin: 0; font-weight: bold;'>Overall
#>  Assessment: Minor quality flags raised - see Recommended Actions below
#> 
#>  <p style='margin-top: 15px; font-size: 0.9em; color: inherit; opacity:
#>  0.75;'>*This summary is written in plain language for clinical
#>  documentation. Copy this text for inclusion in study reports, quality
#>  control logs, or data management plans.*
#> 
#>  <div style='background-color: rgba(138, 155, 172, 0.06); padding:
#>  20px; border-radius: 8px; color: inherit;'><h3 style='color: inherit;
#>  margin-top: 0;'>Recommended Actions
#> 
#>  <p style='font-size: 1.05em; margin-bottom: 20px;'>Based on the
#>  quality assessment, here are specific actions to improve your data
#>  before analysis:
#> 
#>  Little's test does not reject the MCAR assumption for the numeric
#>  variables tested. This does not establish MCAR.
#> 
#>  <div style='background-color: rgba(127, 127, 127, 0.08); color:
#>  inherit; padding: 15px; border-radius: 5px; margin-bottom: 15px;'><h4
#>  style='color: inherit; margin-top: 0;'>82 Duplicate Rows Detected
#> 
#>  Actions:
#> 
#>  <ol style='line-height: 1.8;'>Verify the study key and unit of
#>  observation: Check which patient, visit, specimen or lesion each row
#>  represents against source records.Retain separate observations for the
#>  same patient. Matching selected values alone do not establish a
#>  duplicate.Reconcile only confirmed duplicate entries for the same
#>  observation according to the study protocol. Document any changes.<p
#>  style='margin-top: 20px; font-size: 0.9em; color: inherit; opacity:
#>  0.75;'>*These recommendations are based on general statistical best
#>  practices. Consult with a biostatistician for guidance specific to
#>  your research question and study design.*
```
