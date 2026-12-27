# ClinicoPath Descriptives 04: Data Quality Assessment for Clinical Research

## Introduction

Data quality assessment is fundamental to reliable clinical research.
This vignette demonstrates comprehensive data exploration and quality
assessment techniques using ClinicoPathDescriptives, including missing
data analysis, distribution assessment, outlier detection, and
leading-digit screening with Benford’s law.

## Data Quality Framework

### Quality Dimensions

1.  **Completeness**: Presence of missing data
2.  **Consistency**: Logical relationships between variables
3.  **Accuracy**: Conformance to expected patterns
4.  **Validity**: Adherence to defined formats and ranges
5.  **Integrity**: Referential and business rule compliance

``` r

library(ClinicoPathDescriptives)
library(dplyr)
library(tidyr)
library(ggplot2)
library(knitr)

# Load the dataset
data(histopathology)

# Numeric codes in this example represent categories. Preserve the original data.
coded <- histopathology
code_vars <- c("Grade", "TStage", "Outcome", "Rater 1", "Rater 2", "Rater 3",
               "Rater A", "Rater B", "New Test", "Golden Standart")
coded[code_vars] <- lapply(coded[code_vars], factor)

# Initial data overview
cat("Dataset Dimensions:", dim(histopathology), "\n")
cat("Variables:", ncol(histopathology), "\n")
cat("Observations:", nrow(histopathology), "\n\n")

# Variable types overview
str(histopathology, give.attr = FALSE)
```

## Phase 1: Completeness Assessment

### Missing Data Analysis

Record why each value is missing. For example, a test that was never
indicated and a measurement lost during data entry require different
follow-up. Compare rates by site and group, even when the overall
percentage is small.

``` r

# Calculate missing data percentages
missing_summary <- histopathology %>%
  summarise_all(~sum(is.na(.))) %>%
  pivot_longer(everything(), names_to = "Variable", values_to = "Missing_Count") %>%
  mutate(
    Missing_Percentage = 100 * Missing_Count / nrow(histopathology)
  ) %>%
  arrange(desc(Missing_Percentage))

# Display missing data summary
kable(missing_summary %>% filter(Missing_Count > 0),
      caption = "Missing Data Summary",
      col.names = c("Variable", "Missing Count", "Missing %"), digits = 1)
```

The same assessment is available as a shipped analysis.
[`dataquality()`](https://www.serdarbalci.com/ClinicoPathDescriptives/reference/dataquality.md)
covers a set of variables at once, and
[`checkdata()`](https://www.serdarbalci.com/ClinicoPathDescriptives/reference/checkdata.md)
drills into a single variable:

``` r

# Multi-variable visual quality overview
dataquality(
  data = coded,
  vars = c("Age", "Sex", "Grade", "TStage", "MeasurementA", "MeasurementB"),
  check_duplicates = TRUE,           # default FALSE
  check_missing = TRUE,              # default FALSE
  row_level_duplicates = FALSE,      # default FALSE
  plot_data_overview = TRUE,         # default FALSE
  plot_missing_patterns = TRUE,      # default FALSE
  plot_data_types = FALSE,           # default FALSE
  missing_threshold_visual = 10,     # default 10 (%)
  showSummary = TRUE,                # default TRUE
  showRecommendations = TRUE,        # default TRUE
  showExplanations = TRUE            # default FALSE
)

# Single-variable deep dive
checkdata(
  data = histopathology,
  var = "Age",
  showOutliers = TRUE,               # default TRUE
  showDistribution = TRUE,           # default FALSE
  showDuplicates = TRUE,             # default FALSE
  showPatterns = FALSE,              # default FALSE
  rareCategoryThreshold = 5,         # default 5 (%)
  clinicalValidation = TRUE,         # default TRUE
  outlierTransform = "none",         # none | log | sqrt
  mcarTest = FALSE,                  # default FALSE
  cvMinMean = 0.01                   # default 0.01
)
```

Use `dataquality_test.omv` to try the three plots and change the 10%
flag threshold. The missingness percentages refer to individual columns.
A row must have a value in **every selected column** to count as
complete. Recode empty labels and special missing-value codes before
comparing screens.

Little’s test concerns only the eligible numeric variables. Use a
prespecified panel of 2–53 varying continuous measurements. **Test N**
includes rows with at least one observed measurement in this panel. The
descriptive rates include all records. For example, with 100 records, 10
missing every panel measurement and 15 missing only some, the test uses
90 records and 75 are complete for the panel.

Among the test rows, more than 31 incomplete measurements or a row
missing all 31 incomplete measurements prevents the calculation. A small
p-value is evidence against MCAR under the test assumptions. A larger
one cannot establish MCAR, and this test cannot distinguish MAR from
MNAR. The single-variable `mcarTest` option only explains why Little’s
test needs additional variables.

### Completeness by Variable Type

``` r

# Analyze completeness by variable groups
demographic_vars <- c("Age", "Sex", "Race")
pathology_vars <- c("Grade", "TStage", "LVI", "PNI", "LymphNodeMetastasis")
biomarker_vars <- c("MeasurementA", "MeasurementB", "Anti-X-intensity", "Anti-Y-intensity")
outcome_vars <- c("Outcome", "Death", "OverallTime", "Mortality5yr")

# Function to calculate completeness for variable groups
assess_completeness <- function(data, vars, group_name) {
  if(all(vars %in% names(data))) {
    completeness <- data %>%
      select(all_of(vars)) %>%
      summarise_all(~sum(!is.na(.))) %>%
      pivot_longer(everything(), names_to = "Variable", values_to = "Complete_Count") %>%
      mutate(
        Group = group_name,
        Completeness_Rate = round(Complete_Count / nrow(data) * 100, 1)
      )
    return(completeness)
  }
  return(NULL)
}

# Assess each variable group
completeness_by_group <- bind_rows(
  assess_completeness(histopathology, demographic_vars, "Demographics"),
  assess_completeness(histopathology, pathology_vars, "Pathology"),
  assess_completeness(histopathology, biomarker_vars, "Biomarkers"),
  assess_completeness(histopathology, outcome_vars, "Outcomes")
) %>%
  filter(!is.null(.))

# Summary by group
group_summary <- completeness_by_group %>%
  group_by(Group) %>%
  summarise(
    Variables = n(),
    Mean_Completeness = round(mean(Completeness_Rate), 1),
    Min_Completeness = round(min(Completeness_Rate), 1),
    .groups = 'drop'
  )

kable(group_summary,
      caption = "Data Completeness by Variable Group",
      col.names = c("Variable Group", "Variables", "Mean Completeness (%)", "Min Completeness (%)"))
```

## Phase 2: Distribution Assessment

### Continuous Variables Analysis

``` r

# Analyze distributions of continuous variables
continuous_vars <- c("Age", "OverallTime", "MeasurementA", "MeasurementB")

summarydata(
  data = histopathology,
  vars = !!continuous_vars,  # inject a vector of column names
  distr = TRUE,
  outliers = TRUE
)
```

### Categorical Variables Analysis

``` r

# Analyze categorical variable distributions
categorical_vars <- c("Sex", "Grade", "TStage", "Group", "LVI", "PNI")

reportcat(data = coded, vars = !!categorical_vars)
```

### Variable Relationship Overview

``` r

# Hierarchical overview of key variables
vartree(
  data = coded,
  vars = c("Group", "Grade", "TStage"),
  percvarLevel = NULL, pruneLevel1 = NULL, pruneLevel2 = NULL,
  followLevel1 = NULL, followLevel2 = NULL,
  excl = FALSE, vp = TRUE, nodelabel = TRUE
)
```

## Phase 3: Consistency and Logic Checks

### Temporal Consistency

``` r

# Parse the dates in this file and retain the original row numbers.
surgery <- as.Date(histopathology$SurgeryDate, format = "%Y.%m.%d")
follow_up <- as.Date(histopathology$LastFollowUpDate, format = "%Y.%m.%d")
which(is.na(surgery) | is.na(follow_up))  # check missing or unparsed dates
which(follow_up < surgery)               # verify chronology against source data
```

### Logical Relationship Checks

Confirm the event codes, time origin and ascertainment window in the
data dictionary before treating an apparent discrepancy as an error. A
participant last seen before five years may have unknown five-year
status, even with a recorded status at the last visit. The cross tables
below compare recorded labels and cannot verify follow-up.

``` r

# Cross-tabulation to check logical relationships
crosstable(
  data = histopathology,
  vars = "Death",
  group = "Mortality5yr"
)
```

``` r

# Outcome consistency check
crosstable(
  data = coded,
  vars = "Outcome",
  group = "Death"
)
```

### Grade-Stage Relationship Assessment

``` r

# Check pathological grade vs stage relationships
crosstable(
  data = coded,
  vars = "Grade",
  group = "TStage"
)
```

## Phase 4: Benford’s Law Analysis

Benford’s law states that in many naturally occurring datasets that span
several orders of magnitude, the leading digit 1 appears about 30.1% of
the time, digit 2 about 17.6%, and so on. A departure from this pattern
is a screening signal: it shows that the values do not follow the
Benford pattern, but it does not identify a cause and is never evidence
of fabrication on its own.

The `benford` analysis gives an assessment only when the variable is
positive, has at least 100 observations, spans at least two orders of
magnitude (at least a 100-fold span after screening for isolated
extremes), and has an expected count of at least one in every digit bin.
Zero or negative values and fewer than 30 observations stop the
analysis. Other limitations can yield “Not assessable” or “Limited
evidence”. With two or three digits it reports “Not assessable at this
digit count” when too many values are recorded with fewer significant
digits than the analysis reads (for example, 7 or 0.4), and recommends
1-digit analysis.

### Financial Amount Analysis

``` r

# Create synthetic financial data suitable for Benford analysis
# Financial amounts typically span multiple orders of magnitude
set.seed(123)
financial_data <- data.frame(
  ID = 1:250,
  FinancialAmount = round(exp(rnorm(250, mean = 7, sd = 2)), 2)
)

# Display data characteristics for Benford analysis
cat("Financial data summary:\n")
print(summary(financial_data$FinancialAmount))
cat("\nRange ratio (must be at least 100, i.e. two orders of magnitude):",
    max(financial_data$FinancialAmount)/min(financial_data$FinancialAmount), "\n")
cat("Sample size (must be at least 100):", nrow(financial_data), "\n")

# benford() takes only `var` and `digits` (Integer, default 2, range 1-3)
benford_financial <- benford(data = financial_data, var = "FinancialAmount", digits = 2)

# The Analysis Summary table; its last row is the Assessment
benford_financial$summary$asDF
```

The assessment reports “No departure detected”. Many of the 90 expected
counts are below five at this sample size. Inspect the one-digit result
as a comparison.

### Expense Amount Analysis (with Anomalies)

``` r

# Create synthetic expense data with potential anomalies
set.seed(456)
expense_data <- data.frame(
  ID = 1:250,
  ExpenseAmount = c(
    round(exp(rnorm(230, mean = 6, sd = 1.5)), 2),  # Natural expenses
    rep(c(1000, 5000, 10000), c(7, 7, 6))  # Repeated round amounts
  )
)

# Display data characteristics
cat("Expense data summary:\n")
print(summary(expense_data$ExpenseAmount))
cat("\nRepeated round amounts:\n")
round_numbers <- expense_data$ExpenseAmount[expense_data$ExpenseAmount %in% c(1000, 5000, 10000)]
cat("Number of repeated round amounts:", length(round_numbers), "\n")
cat("Percentage of entries:", round(length(round_numbers)/nrow(expense_data)*100, 1), "%\n")
cat("Range ratio:", round(max(expense_data$ExpenseAmount)/min(expense_data$ExpenseAmount)), "x\n")

benford_expense <- benford(data = expense_data, var = "ExpenseAmount", digits = 2)
benford_expense$summary$asDF
```

With two leading digits the Assessment is “Departure detected”: the 20
repeated amounts (8% of entries) pile up in the bins 10 and 50. At this
sample size many expected frequencies are below five, so treat the
approximate p-value cautiously. The analysis cannot identify the cause
of the departure. Repeated round amounts can come from fixed fees,
estimates, or rounding conventions as easily as from anything improper,
so the next step is to look at how those entries were recorded. With
`digits = 1` the same data give “No departure detected”, which shows
that a first-digit screen can miss heaping on particular two-digit
values.

### Overall Time Analysis

``` r

# Benford's law analysis for follow-up time
# OverallTime is not suitable for Benford analysis: its range is too narrow
cat("Overall Time data summary:\n")
print(summary(histopathology$OverallTime))
cat("\nRange ratio:", max(histopathology$OverallTime, na.rm=TRUE)/min(histopathology$OverallTime, na.rm=TRUE), "\n")
cat("Sample size:", sum(!is.na(histopathology$OverallTime)), "\n")

# The analysis still runs, warns that the data span less than two orders of
# magnitude, and reports the Assessment as "Not assessable"
benford_time <- benford(data = histopathology, var = "OverallTime", digits = 2)
benford_time$summary$asDF
```

Follow-up time here runs from 2.9 to 58.2 months, a range ratio of about
20 (1.3 orders of magnitude). Below two orders of magnitude the
leading-digit frequencies are set by where the range starts and stops,
so the test statistics are shown but not interpreted. The same applies
to most single clinical measurements.

## Phase 5: Rater Score Comparison

This module describes and cross-tabulates rater scores. Agreement
statistics such as kappa are provided by the separate meddecide module.

### Rater Score Distributions

``` r

# Factor levels preserve the two and three category scales.
reportcat(data = coded, vars = c("Rater 1", "Rater 2", "Rater 3"))
reportcat(data = coded, vars = c("Rater A", "Rater B"))
```

### Rater Cross-tabulation

``` r

crosstable(data = coded, vars = "Rater 1", group = "Rater 2")
```

## Phase 6: Outlier Detection

### Using the shipped `outlierdetection` analysis

``` r

outlierdetection(
  data = histopathology,
  vars = c("Age", "OverallTime", "MeasurementA", "MeasurementB"),
  method_category = "composite",           # univariate | multivariate | composite | all
  univariate_methods = "zscore_robust",    # zscore_robust | zscore | iqr | eti | hdi
  multivariate_methods = "mahalanobis",    # mahalanobis | mahalanobis_robust | mcd | optics | lof
  composite_threshold = 0.5,               # default 0.5
  zscore_threshold = 3.29,                 # default 3.29
  iqr_multiplier = 1.7,                    # default 1.7
  confidence_level = 0.999,                # default 0.999
  show_outlier_table = TRUE,               # default TRUE
  show_method_comparison = TRUE,           # default FALSE
  show_exclusion_summary = TRUE,           # default FALSE
  show_visualization = TRUE,               # default FALSE
  show_interpretation = TRUE,              # default FALSE
  sampleThreshold = 10000,                 # default 10000
  sampleSize = 5000,                       # default 5000
  seed = 123                               # default 123
)
```

#### How sampling affects the count

In composite mode, the individual method selectors are inactive. The
default vote uses robust Z, IQR and, for several variables, classical
Mahalanobis distance. With all three available, at least two must flag a
row.

The analysis first keeps rows with finite measurements on every selected
variable. Above `sampleThreshold` complete rows (default 10,000), it
draws up to `sampleSize` rows (default 5,000). **A sample count can be
higher or lower than the full-data count** because each run estimates
its own cutoffs. Unsampled and incomplete rows remain unevaluated.

For individual record review, raise `sampleThreshold` to cover all
complete rows. The following resampling example illustrates the setting
only.

``` r

# A 12,000-row example built by resampling the bundled data
set.seed(1)
big_cohort <- histopathology[sample(nrow(histopathology), 12000, replace = TRUE), ]

outlierdetection(
  data            = big_cohort,
  vars            = c("Age", "MeasurementA"),
  sampleThreshold = 100000    # above nrow(big_cohort): analyze every complete row
)
```

Alternatively, set `sampleSize` to cover all complete rows. Record the
`seed` and row order to reproduce a sample.

### Statistical Outlier Analysis (manual, for comparison)

The next two examples use the 1.5 × IQR rule separately on each column.
The composite screen above uses a 1.7 multiplier and a shared
complete-case sample, so the counts can differ.

``` r

# Identify potential outliers in continuous variables
outlier_analysis <- histopathology %>%
  select(Age, OverallTime, MeasurementA, MeasurementB) %>%
  summarise_all(
    list(
      Mean = ~round(mean(., na.rm = TRUE), 2),
      SD = ~round(sd(., na.rm = TRUE), 2),
      Q1 = ~round(quantile(., 0.25, na.rm = TRUE), 2),
      Q3 = ~round(quantile(., 0.75, na.rm = TRUE), 2),
      IQR = ~round(IQR(., na.rm = TRUE), 2),
      Lower_Fence = ~round(quantile(., 0.25, na.rm = TRUE) - 1.5 * IQR(., na.rm = TRUE), 2),
      Upper_Fence = ~round(quantile(., 0.75, na.rm = TRUE) + 1.5 * IQR(., na.rm = TRUE), 2)
    )
  ) %>%
  pivot_longer(everything(), names_to = "Stat", values_to = "Value") %>%
  separate(Stat, into = c("Variable", "Statistic"), sep = "_", extra = "merge") %>%
  pivot_wider(names_from = Statistic, values_from = Value)

kable(outlier_analysis,
      caption = "Outlier Detection Statistics",
      digits = 2)
```

### Extreme Value Assessment

``` r

# Count extreme values beyond fences
extreme_values <- histopathology %>%
  summarise(
    Age_Low_Outliers = sum(Age < (quantile(Age, 0.25, na.rm = TRUE) - 1.5 * IQR(Age, na.rm = TRUE)), na.rm = TRUE),
    Age_High_Outliers = sum(Age > (quantile(Age, 0.75, na.rm = TRUE) + 1.5 * IQR(Age, na.rm = TRUE)), na.rm = TRUE),
    Time_Low_Outliers = sum(OverallTime < (quantile(OverallTime, 0.25, na.rm = TRUE) - 1.5 * IQR(OverallTime, na.rm = TRUE)), na.rm = TRUE),
    Time_High_Outliers = sum(OverallTime > (quantile(OverallTime, 0.75, na.rm = TRUE) + 1.5 * IQR(OverallTime, na.rm = TRUE)), na.rm = TRUE),
    MeasA_Low_Outliers = sum(MeasurementA < (quantile(MeasurementA, 0.25, na.rm = TRUE) - 1.5 * IQR(MeasurementA, na.rm = TRUE)), na.rm = TRUE),
    MeasA_High_Outliers = sum(MeasurementA > (quantile(MeasurementA, 0.75, na.rm = TRUE) + 1.5 * IQR(MeasurementA, na.rm = TRUE)), na.rm = TRUE)
  ) %>%
  pivot_longer(everything(), names_to = "Variable_Type", values_to = "Outlier_Count") %>%
  separate(Variable_Type, into = c("Variable", "Outlier_Type"), sep = "_", extra = "merge")

kable(extreme_values,
      caption = "Extreme Value Counts by Variable")
```

## Phase 7: Diagnostic Test Columns

### Test Result Cross-tabulation

A cross table shows how a new test and the reference standard were
recorded against each other. Sensitivity, specificity, and related
measures are provided by the separate meddecide module.

``` r

# "Golden Standart" is the spelling in the supplied data.
crosstable(data = coded, vars = "New Test", group = "Golden Standart")
```

### Validity Assessment

``` r

# Inspect the recorded indicator. Verify its definition in the data dictionary.
reportcat(data = coded, vars = "Valid")
```

## Phase 8: Data Quality Dashboard

### Overall Quality Metrics

``` r

# Create comprehensive quality summary
quality_metrics <- data.frame(
  Metric = c(
    "Total Observations",
    "Total Variables", 
    "Complete Cases",
    "Variables with No Missing Data",
    "Variables with at most 5% Missing",
    "Variables with >20% Missing",
    "Mean Completeness Rate"
  ),
  Value = c(
    nrow(histopathology),
    ncol(histopathology),
    sum(complete.cases(histopathology)),
    sum(missing_summary$Missing_Count == 0),
    sum(missing_summary$Missing_Percentage <= 5),
    sum(missing_summary$Missing_Percentage > 20),
    paste0(round(mean(100 - missing_summary$Missing_Percentage), 1), "%")
  )
)

kable(quality_metrics,
      caption = "Data Quality Dashboard")
```

### Quality Recommendations

These bands organize a review list. They cannot establish the cause or
impact of missing data. Decide how to handle missingness from the study
design, variable role, reasons for missing values and sensitivity
analyses.

``` r

# Generate quality recommendations
high_missing <- missing_summary %>%
  filter(Missing_Percentage > 20) %>%
  pull(Variable)

moderate_missing <- missing_summary %>%
  filter(Missing_Percentage > 5 & Missing_Percentage <= 20) %>%
  pull(Variable)

recommendations <- data.frame(
  Priority = c("High", "Medium", "Low"),
  Action = c(
    ifelse(length(high_missing) > 0, 
           paste("Investigate high missing data in:", paste(high_missing, collapse = ", ")),
           "No variable above 20% missing"),
    ifelse(length(moderate_missing) > 0,
           paste("Review missingness by group for:", paste(moderate_missing, collapse = ", ")),
           "No variable above 5% and up to 20% missing"),
    "Continue routine quality monitoring"
  )
)

kable(recommendations,
      caption = "Data Quality Recommendations")
```

## Phase 9: Reporting Quality Issues

### Missing Data Patterns

``` r

# Analyze missing data patterns
if(any(missing_summary$Missing_Count > 0)) {
  # Create missing data profile
  missing_profile <- histopathology %>%
    mutate_all(~ifelse(is.na(.), "Missing", "Present")) %>%
    pivot_longer(everything(), names_to = "Variable", values_to = "Status") %>%
    count(Variable, Status) %>%
    pivot_wider(names_from = Status, values_from = n, values_fill = 0) %>%
    mutate(
      Total = Missing + Present,
      Missing_Rate = round(Missing / Total * 100, 1)
    ) %>%
    filter(Missing > 0) %>%
    arrange(desc(Missing_Rate))
  
  kable(missing_profile,
        caption = "Missing Data Profile")
}
```

### Benford’s Law Assessment Summary

``` r

# Collect the Assessment row from the three Benford analyses run in Phase 4
benford_assessment <- function(res) {
  s <- res$summary$asDF
  s$value[s$statistic == "Assessment"]
}

benford_summary <- data.frame(
  Variable = c("FinancialAmount", "ExpenseAmount", "OverallTime"),
  Assessment = c(
    benford_assessment(benford_financial),
    benford_assessment(benford_expense),
    benford_assessment(benford_time)
  )
)

kable(benford_summary,
      caption = "Benford's Law Assessment Summary")
```

## Implementation in jamovi

Data quality assessment functions are available in jamovi:

1.  **Benford’s Law**:
    `Exploration > ClinicoPath Data Quality > Benford Analysis`
2.  **Single Variable Quality Check**:
    `Exploration > ClinicoPath Data Quality > Single Variable Quality Check`
3.  **Multi-Variable Visual Quality**:
    `Exploration > ClinicoPath Data Quality > Multi-Variable Visual Quality`
4.  **Outlier Detection**:
    `Exploration > ClinicoPath Data Quality > Outlier Detection`
5.  **Variable Summary**:
    `Exploration > ClinicoPath Descriptives > Summary of Continuous Variables`
    / `Summary of Categorical Variables`
6.  **Cross-tabulations**:
    `Exploration > ClinicoPath Comparisons > Cross Tables`
7.  **Variable Tree**:
    `Exploration > ClinicoPath Descriptive Plots > Variable Tree`

## Conclusions

This comprehensive data quality assessment provides:

1.  **Completeness Evaluation**: Systematic missing data analysis
2.  **Consistency Checks**: Logical relationship validation
3.  **Distribution review** — Identify extreme values to verify against
    source records
4.  **Leading-Digit Screening**: Benford’s law analysis, where the
    variable is suitable for it
5.  **Rater Comparison**: Descriptive cross-tabulation of rater scores

Document the source checks, corrections and unresolved uncertainties
alongside the analysis.

## Best Practices

- Perform quality assessment before any statistical analysis
- Document and investigate any quality issues found
- Establish quality thresholds appropriate for your research context
- Implement ongoing quality monitoring throughout data collection
- Use multiple quality assessment methods for comprehensive evaluation
