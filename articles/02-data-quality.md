# Data Quality Assessment and Exploration

## Introduction

Data quality assessment is fundamental to reliable clinical research.
This vignette demonstrates essential data exploration and quality
assessment techniques using ClinicoPathDescriptives.

## Basic Setup

``` r

library(ClinicoPathDescriptives)
library(dplyr)
library(tidyr)
library(ggplot2)
library(knitr)

# Load the dataset
data(histopathology)

# Initial data overview
cat("Dataset Dimensions:", dim(histopathology), "\n")
cat("Variables:", ncol(histopathology), "\n")
cat("Observations:", nrow(histopathology), "\n\n")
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

## Phase 2: Distribution Assessment

### Continuous Variables Analysis

``` r

# Analyze distributions of continuous variables
continuous_vars <- c("Age", "OverallTime", "MeasurementA", "MeasurementB")

# Basic summary statistics
summary(histopathology[continuous_vars])

# Summarize location and spread. These two numbers cannot establish normality.
cat("\nDistribution Assessment:\n")
for(var in continuous_vars) {
  if(var %in% names(histopathology)) {
    cat(paste(var, "- Mean:", round(mean(histopathology[[var]], na.rm = TRUE), 2), 
              "SD:", round(sd(histopathology[[var]], na.rm = TRUE), 2), "\n"))
  }
}
```

### Categorical Variables Analysis

``` r

# Analyze categorical variable distributions
categorical_vars <- c("Sex", "Grade", "TStage", "Group", "LVI", "PNI")

# Basic frequency tables for categorical variables
cat("Categorical Variables Distribution:\n\n")
for(var in categorical_vars) {
  if(var %in% names(histopathology)) {
    cat(paste("==", var, "==\n"))
    print(table(histopathology[[var]], useNA = "ifany"))
    cat("\n")
  }
}
```

## Phase 3: Quality Assessment with ClinicoPathDescriptives Functions

### Cross-tabulation Analysis

``` r

# Example of proper crosstable usage
crosstable(
  data = histopathology,
  vars = c("Grade_Level", "LVI"),
  group = "Group"
)
```

### Data Summary

``` r

# Example of proper summarydata usage.
# summarydata() takes: vars, distr, outliers, report_sentences, show_guidance,
# distribution_plots, summary_text, styledTable.
summarydata(
  data = histopathology,
  vars = c("Age", "OverallTime"),
  distr = TRUE,
  outliers = TRUE
)
```

### Categorical Reporting

``` r

# Example of proper reportcat usage.
# `vars` only accepts categorical variables, so use Grade_Level (character)
# rather than Grade (numeric).
reportcat(
  data = histopathology,
  vars = c("Sex", "Grade_Level", "LVI", "PNI")
)
```

## Phase 4: Advanced Quality Assessment

### Benford’s Law Analysis

``` r

# Leading-digit screening with Benford's law.
# The variable must be positive and span at least two orders of magnitude.
set.seed(123)
benford_data <- data.frame(
  financial_amounts = round(rlnorm(300, 8, 2))
)

# Run Benford analysis
benford(
  data = benford_data,
  var = "financial_amounts",
  digits = 1  # nine bins for this sample size
)
```

A departure from Benford’s law is a screening signal that the values
deserve a closer look (rounding, unit changes, thresholds, mixed
sources). It is never evidence of fraud on its own.

### Agreement Analysis

The **meddecide** module provides inter-rater agreement analyses.

## Best Practices Summary

### Data Quality Checklist

1.  **Completeness**: Check for missing data patterns
2.  **Consistency**: Verify logical relationships between variables
3.  **Accuracy** — Verify selected values against source records
4.  **Validity**: Confirm data formats and ranges
5.  **Reliability**: Test inter-rater agreement when applicable
    (meddecide module)

### Reading the flags

Set a review threshold that reflects the importance of each variable in
your study. The percentage missing alone cannot establish whether
restricting an analysis to complete cases will introduce bias.

Try **Multi-Variable Visual Quality** in `dataquality_test.omv` to see
how the threshold works. Then compare the single-variable screens in
`checkdata_test.omv`. A grade A variable can still have a failed
plausibility check, so read the component breakdown. For example, the
creatinine rule is a heuristic. A measurement of 12 mg/L and one of 1.2
mg/dL receive the same assessment. Confirm the units and study
population before interpreting a flag.

For **Little’s MCAR test**, compare the reported **Test N** with the
full sample size. A record with no observed eligible numeric measurement
still counts toward the descriptive missingness rates. The test uses
records with at least one observed eligible measurement. A complete case
requires every selected variable to be observed.

For Benford screening, “No departure detected” concerns only the leading
digits. Check recording precision and expected bin counts before
interpreting the result.

## Conclusion

Document the source checks, corrections and unresolved uncertainties
alongside the analysis. For detailed function usage and advanced
examples, consult the individual function vignettes.

## Best Practices

- Perform quality assessment before any statistical analysis
- Document and investigate any quality issues found
- Establish quality thresholds appropriate for your research context
- Implement ongoing quality monitoring throughout data collection
- Use multiple quality assessment methods for comprehensive evaluation
