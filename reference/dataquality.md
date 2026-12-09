# Multi-Variable Visual Quality

This module provides data quality assessment including duplicate
detection, missing value analysis, and data completeness summary
(similar to sumvar's dup() function).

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

  Variables to assess for data quality. At least one variable must be
  selected; the analysis does not fall back to the whole dataset.

- check_duplicates:

  If TRUE, analyzes duplicate values within each variable or across the
  entire dataset.

- check_missing:

  If TRUE, provides detailed missing value statistics and patterns.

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

|                               |     |     |     |     |                |
|-------------------------------|-----|-----|-----|-----|----------------|
| `results$notices`             |     |     |     |     | a preformatted |
| `results$todo`                |     |     |     |     | a html         |
| `results$qualitySummary`      |     |     |     |     | a table        |
| `results$visualOverview`      |     |     |     |     | a table        |
| `results$text`                |     |     |     |     | a html         |
| `results$summary`             |     |     |     |     | a html         |
| `results$recommendations`     |     |     |     |     | a html         |
| `results$explanations`        |     |     |     |     | a html         |
| `results$plotDataOverview`    |     |     |     |     | an image       |
| `results$plotMissingPatterns` |     |     |     |     | an image       |
| `results$plotDataTypes`       |     |     |     |     | an image       |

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
#>  ────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────── 
#>    Variable    Type         N      Missing    %Missing    Unique    %Duplicates    Constant    High card    Outliers    %Outliers   
#>  ────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────── 
#>    Age         numeric      250          1      0.40 %        49        80.32 %    No          No                  0       0.00 %   
#>    Sex         character    250          1      0.40 %         2        99.20 %    No          No                                   
#>    Grade       numeric      250          1      0.40 %         3        98.80 %    No          No                  0       0.00 %   
#>  ────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────── 
#>    Note. Flags: constant (zero-variance) variables, high cardinality (many unique values), and IQR-based outlier counts for
#>    numeric variables. The constant flag identifies variables with no variation at all; it does not screen for the broader
#>    near-zero variance case (very low but non-zero variation), for which caret::nearZeroVar() is the appropriate tool. The
#>    high-cardinality flag is applied to categorical and text variables only - many distinct values are expected and normal for a
#>    continuous measurement, so numeric variables are deliberately never flagged. A high %Duplicates is expected for categorical
#>    variables with few levels (a binary variable in n=500 reads about 99.6%) and only signals a problem for identifier
#>    variables. Read %Outliers rather than the raw count: under the 1.5×IQR rule about 0.7% of normally distributed observations
#>    fall outside the fences (the expected proportion does not grow with sample size, though it is estimated imprecisely in small
#>    samples, and the rule is not applied at all to variables with 10 or fewer non-missing values).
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
#>  but this does not prove that the data are MCAR. Computed on the 2
#>  numeric variable(s) (Age, Grade); missingness in the 1 non-numeric
#>  variable(s) was not tested. Little's test assumes multivariate
#>  normality within missing-data patterns and has little power when
#>  patterns contain few cases.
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
#>  inherit;'><h3 style='color: #2e7d32; margin-top: 0;'> Plain-Language
#>  Summary
#> 
#>  <div style='background-color: rgba(127, 127, 127, 0.08); color:
#>  inherit; padding: 15px; border-radius: 5px; margin-bottom: 15px;'><p
#>  style='font-size: 1.1em; line-height: 1.6;'>Analyzed 3 variables from
#>  250 observations.
#> 
#>  <h4 style='color: #2e7d32; margin-top: 15px;'>Key Findings:
#> 
#>  <ul style='line-height: 1.8;'>Missing Data: 0 variables exceed 10%
#>  missing thresholdDuplicates: 82 duplicate rows detected - review for
#>  data entry errors or valid repetitionsSample Size: n=250 - good for
#>  most statistical analyses<div style='background-color: rgba(255, 195,
#>  5, 0.2); color: inherit; padding: 15px; border-radius: 5px;
#>  border-left: 4px solid #ff8f00;'><p style='margin: 0; font-weight:
#>  bold;'>Overall Assessment: Minor quality flags raised - see
#>  Recommended Actions below
#> 
#>  <p style='margin-top: 15px; font-size: 0.9em; color: inherit; opacity:
#>  0.75;'>* This summary is written in plain language for clinical
#>  documentation. Copy this text for inclusion in study reports, quality
#>  control logs, or data management plans.*
#> 
#>  <div style='background-color: rgba(255, 169, 33, 0.14); padding: 20px;
#>  border-radius: 8px; border-left: 5px solid #ff8f00; color:
#>  inherit;'><h3 style='color: #e65100; margin-top: 0;'> Recommended
#>  Actions
#> 
#>  <p style='font-size: 1.05em; margin-bottom: 20px;'>Based on the
#>  quality assessment, here are specific actions to improve your data
#>  before analysis:
#> 
#>  <div style='background-color: rgba(127, 127, 127, 0.08); color:
#>  inherit; padding: 15px; border-radius: 5px; margin-bottom: 15px;'><h4
#>  style='color: #e65100; margin-top: 0;'> 82 duplicate rows Detected
#> 
#>  Actions:
#> 
#>  <ol style='line-height: 1.8;'>Review patient identifiers: Check if
#>  duplicates represent same patient (data entry error) or different
#>  patientsIf same patient: Merge records, keeping most complete/recent
#>  dataIf different patients: Check for ID assignment errorsRemove true
#>  duplicates: Use dplyr::distinct() after verification<p
#>  style='margin-top: 20px; font-size: 0.9em; color: inherit; opacity:
#>  0.75;'>* These recommendations are based on general statistical best
#>  practices. Consult with a biostatistician for guidance specific to
#>  your research question and study design.*
```
