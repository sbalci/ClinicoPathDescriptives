# Data Quality Assessment - Comprehensive Guide for Clinical Research

## Introduction to Data Quality Assessment

Data quality assessment forms the foundation of reliable clinical
research and evidence-based medicine. This comprehensive guide
demonstrates how to systematically evaluate data integrity,
completeness, and reliability using the `checkdata` analysis (Single
Variable Quality Check) of ClinicoPathDescriptives.

### What is Data Quality Assessment?

#### **Core Principles**

Data quality assessment evaluates multiple dimensions of data integrity
to ensure fitness for clinical use:

- **Completeness**: Extent of missing data and its impact on analysis
- **Accuracy**: Correctness of data values and absence of systematic
  errors
- **Consistency**: Uniformity of data format and absence of
  contradictions
- **Precision**: Appropriate level of detail for intended analyses
- **Timeliness**: Currency and relevance of data for research questions

#### **Critical Quality Dimensions**

**📊 Completeness Assessment**: Missing data patterns and impact -
Random vs. systematic missingness - Missing data mechanisms (MCAR, MAR,
MNAR) - Prespecified prompts for reviewing missingness - Imputation
feasibility assessment

**🎯 Accuracy Evaluation**: Data correctness and outlier detection -
Consensus outlier identification (Z-score \|z\| \> 3, 1.5 x IQR fence,
MAD-based modified Z-score \> 3.5; a value is flagged when at least two
methods agree) - Biological plausibility assessment - Checking possible
data entry errors against source records - Measurement precision
evaluation

**🔍 Distribution Analysis**: Statistical characteristics and
assumptions - Normality assessment and skewness evaluation - Variability
quantification (CV, IQR) - Range validation and boundary checking -
Distribution shape characterization

**🔄 Pattern Recognition**: Systematic data issues identification -
Duplicate value detection - Clustering and systematic bias - Temporal
patterns in data collection - Subgroup-specific quality issues

### Why Data Quality Matters in Clinical Research?

#### **Regulatory and Scientific Standards**

- **ICH E6 Good Clinical Practice**: documented quality management of
  trial data (the guideline sets no numeric thresholds for missingness
  or outliers)
- **EMA Standards**: Clinical data management and integrity expectations
- **Journal Requirements**: CONSORT, STROBE, and other reporting
  guidelines
- **Institutional Standards**: IRB/Ethics committee data quality
  requirements

#### **Clinical Impact**

1.  **Patient Safety**: Incorrect data can lead to harmful treatment
    decisions
2.  **Treatment Efficacy**: Poor data quality can mask or exaggerate
    treatment effects
3.  **Resource Allocation**: Flawed conclusions waste healthcare
    resources
4.  **Regulatory Approval**: Data quality issues can delay or prevent
    drug approvals
5.  **Clinical Guidelines**: Poor quality data undermines evidence-based
    recommendations

## Getting Started with Data Quality Assessment

### Load Required Libraries and Data

``` r

library(ClinicoPathDescriptives)
library(dplyr)
library(ggplot2)
library(knitr)

# `%&%` is a small convenience operator used throughout this vignette to build
# separator rules, e.g. "=" %&% rep("=", 50) %&% "\n". Base R has no such
# operator, so it is defined here - without this the helper chunks below fail
# with 'could not find function "%&%"'.
#
# It COLLAPSES its operands into a single string. paste0() alone would not do:
# paste0("=", rep("=", 50)) is vectorised and returns fifty two-character
# strings rather than one fifty-one character rule.
`%&%` <- function(a, b) paste(c(a, b), collapse = "")

# Load the clinical datasets
data("histopathology")
data("treatmentResponse")

# Display overview of available datasets
cat("📊 Clinical Research Datasets Loaded:\n")
```

    ## 📊 Clinical Research Datasets Loaded:

``` r

cat("   - histopathology: Pathological research data (", nrow(histopathology), " patients)\n")
```

    ##    - histopathology: Pathological research data ( 250  patients)

``` r

cat("   - treatmentResponse: Treatment outcome data (", nrow(treatmentResponse), " patients)\n")
```

    ##    - treatmentResponse: Treatment outcome data ( 250  patients)

### Basic Data Quality Workflow

The data quality assessment workflow in jamovi follows these systematic
steps:

1.  **Variable Selection**: Choose variable for quality assessment
2.  **Completeness Analysis**: Evaluate missing data patterns
3.  **Outlier Detection**: Identify potential data errors
4.  **Distribution Assessment**: Analyze statistical characteristics
5.  **Pattern Recognition**: Detect systematic data issues
6.  **Quality Grading**: Assign overall quality score (A-D)
7.  **Recommendation Generation**: Provide actionable next steps

## Core Examples and Applications

### Start in the Data Library

Open `checkdata_test.omv`. In the results pane, select the analysis for
`study_site`. It enables the distribution, duplicate, pattern and
explanatory panels. Look for repeated site labels, which are expected
when a site enrolls several participants. Compare the screens for
`age_perfect` and `alt_high_outliers`. Select **Distribution analysis**
and **Data patterns** on one numeric screen, then inspect the additional
tables.

### Example 1: Age recorded in years

Verify the measurement unit in the source data before enabling
**Clinical plausibility checks** (`clinicalValidation`, on by default).
These rules use the column name and sometimes the sample median. For
example, the age rule uses years and skips labels indicating hours.
Confirm inferred units against the study dictionary. Disable the checks
when the units or population do not match the rules.

The creatinine screen uses the same **heuristic** in all four units. Its
inclusive range is 0.3–10 mg/dL, equivalent to 3–100 mg/L, 26.52–884
µmol/L or 0.02652–0.884 mmol/L. The [National Kidney
Foundation](https://www.kidney.org/recommendations-implementing-ckd-epi-2021-race-free-egfr-calculation-guidelines-clinical)
gives the conversion of 1 mg/dL to 88.4 µmol/L. The module uses these
limits to prompt a data review. Consult the laboratory’s reference
interval for clinical interpretation. Results retain the original
measurement units.

For example, 12 mg/L and 1.2 mg/dL give the same flag. Both represent
106.08 µmol/L. Check the unit in the column name before comparing sites.

``` r

# Examine the age column and review its component scores
age_quality_assessment <- checkdata(
  data = histopathology,
  var = "Age",
  showOutliers = TRUE,
  showDistribution = TRUE,
  showDuplicates = TRUE,
  showPatterns = TRUE
)

# View the comprehensive quality assessment
print(age_quality_assessment$qualityText) # Overall quality summary
print(age_quality_assessment$missingVals) # Missing data analysis
print(age_quality_assessment$distribution) # Statistical characteristics
print(age_quality_assessment$outliers) # Outlier detection results
```

Check the recorded age range against the study’s eligibility criteria.
The module screens for negative ages and ages above 120 years. These
broad rules cannot verify dates of birth or inclusion criteria. Read the
**Data patterns** table and the score breakdown even with grade A. The
optional narrative can say that no issue was found despite a failed
plausibility check.

### Example 2: Laboratory Measurement Quality Assessment

Evaluating quality of laboratory measurements with potential precision
issues.

``` r

# Assess quality of measurement variable
measurement_quality <- checkdata(
  data = histopathology,
  var = "MeasurementA",
  showOutliers = TRUE,
  showDistribution = TRUE,
  showDuplicates = FALSE, # Less relevant for continuous measures
  showPatterns = TRUE
)

# Examine distribution characteristics
print(measurement_quality$distribution)

# Review outlier analysis
print(measurement_quality$outliers)

# Check for systematic patterns
print(measurement_quality$patterns)
```

**Key Assessment Areas for Laboratory Data:** - **Precision**: Assay
precision (CV of replicate measurements) cannot be read from the
between-patient spread reported here; take it from the assay
validation - Check extreme values against source records, units and
assay limits - **Missing Data**: Equipment failures can create
systematic gaps - **Distribution**: May be log-normal for many
biomarkers

### Example 3: Categorical Variable Quality Assessment

Analyzing categorical clinical variables like treatment groups or
outcomes.

``` r

# Assess quality of categorical outcome variable
outcome_quality <- checkdata(
  data = histopathology,
  var = "Death",
  showOutliers = FALSE, # Not applicable for categorical
  showDistribution = TRUE,  # Category counts, mode and balance
  showDuplicates = TRUE, # Important for category balance
  showPatterns = TRUE
)

# Examine missing data patterns
print(outcome_quality$missingVals)

# Review duplicate analysis (category frequencies)
print(outcome_quality$duplicates)

# Check for data patterns
print(outcome_quality$patterns)
```

**Categorical Data Quality Considerations:** - Check whether uncommon
categories reflect the population or coding errors - **Missing
Categories**: May indicate systematic collection issues - **Unexpected
Categories**: Could signal data entry errors - **Completeness**:
Critical for primary endpoints

### Example 4: Data Quality Across Multiple Variables

Systematically assessing quality across an entire dataset.

``` r

# Define variables for comprehensive assessment
coded <- histopathology
coded$TStage <- factor(coded$TStage)
key_variables <- c("Age", "Grade_Level", "TStage", "MeasurementA", "MeasurementB")

# Function to assess multiple variables
assess_multiple_variables <- function(data, variables) {
  results <- list()

  for (var in variables) {
    if (var %in% names(data)) {
      cat("Assessing variable:", var, "\n")

      # Determine if numeric or categorical
      is_numeric <- is.numeric(data[[var]])

      # `!!` is required inside a loop: jmvcore resolves a bare symbol to its
      # own NAME, so a plain `var = var` asks for a column literally called
      # "var" and fails with "invalid 'row.names' length".
      results[[var]] <- checkdata(
        data = data,
        var = !!var,
        showOutliers = is_numeric,
        showDistribution = TRUE,
        showDuplicates = TRUE,
        showPatterns = TRUE
      )
    }
  }

  return(results)
}

# Perform comprehensive assessment
comprehensive_assessment <- assess_multiple_variables(coded, key_variables)

# Summarize quality grades across variables
for (var_name in names(comprehensive_assessment)) {
  cat("Variable:", var_name, "\n")
  cat("Quality Summary:\n")
  print(comprehensive_assessment[[var_name]]$qualityText)
  cat("\n" %&% rep("=", 50) %&% "\n")
}
```

**Multi-Variable Quality Dashboard Benefits:** - **Systematic
Coverage**: Ensures no critical variables are overlooked - **Comparative
Assessment**: Identifies relative quality issues - **Resource
Prioritization**: Focuses data cleaning efforts - **Documentation**:
Creates comprehensive quality audit trail

### Example 5: Treatment Response Data Quality

Specialized assessment for treatment outcome variables.

``` r

# Assess treatment response data quality
response_quality <- checkdata(
  data = treatmentResponse,
  var = "ResponseValue",
  showOutliers = TRUE,
  showDistribution = TRUE,
  showDuplicates = TRUE,
  showPatterns = TRUE
)

# Detailed analysis of treatment response quality
print("TREATMENT RESPONSE DATA QUALITY ASSESSMENT")
print("=" %&% rep("=", 50))

print("Missing Data Analysis:")
print(response_quality$missingVals)

print("\nDistribution Characteristics:")
print(response_quality$distribution)

print("\nOutlier Detection:")
print(response_quality$outliers)

print("\nOverall Quality Assessment:")
print(response_quality$qualityText)
```

**Points to Check for Treatment Response Data:** - **Completeness**:
Report the proportion missing and the reasons - **Range**: Clinically
meaningful and biologically plausible - **Outliers**: Require clinical
review and documentation - Compare missingness by treatment group and
visit when those data are available

## Advanced Data Quality Assessment

### Understanding the Heuristic Quality Grade

`checkdata` starts from a score of 100 and subtracts penalties in five
components. The Quality Assessment Summary lists the penalty applied in
each component next to its maximum, so the grade can always be traced.

| Component | Penalty |
|----|----|
| Missing data | \> 5%: 5 points; \> 15%: 15; \> 30%: 25; \> 50%: 40 |
| Outliers (consensus-flagged share of complete values) | \> 5%: 10 points; \> 10%: 20; \> 15%: 30 |
| Variability | 25 points when every complete value is identical |
| Clinical plausibility (`clinicalValidation = TRUE`) | 5 points per issue found, at most 20 |
| Sample size (complete values) | \< 50: 5 points; \< 30: 15; \< 10: 30 |

| Score    | Grade | Label     |
|----------|-------|-----------|
| 90-100   | A     | Excellent |
| 80-89    | B     | Good      |
| 70-79    | C     | Fair      |
| below 70 | D     | Poor      |

The outlier component carries no penalty when outlier analysis is
switched off, when the variable is not numeric, when there are too few
values to screen, when the flags are informative-only (below n = 10 or
fewer than two usable rules), or when a high raw outlier rate is
explained by right skewness (it drops after a log transform, or after a
square-root transform when the variable contains zeros).

The thresholds are rules of thumb. The grade is a screening aid, not an
externally validated quality metric, and it is not a verdict on whether
a variable can be analyzed.

The outlier screen needs at least four complete values. At ten or more
complete values, two usable methods must agree for consensus. A sample
Z-score cannot exceed three in magnitude until there are at least eleven
values. A zero MAD disables modified Z, and IQR fences are withheld on
varying data with zero IQR or more than two thirds tied at one value. An
informative-only flag can still identify a transcription error.

At any grade, examine all the component penalties. Even one failed
plausibility check costs only five points, leaving a score of 95 if the
other components incur no penalties. Document which rules were
applicable and verify the original records before deciding how to
proceed.

### Missing Data Pattern Analysis

Single-variable screens describe how much is missing. Runs and
final-quarter checks describe where gaps occur **in row order**. Sorting
by a value can create an apparent pattern. Interpret these checks only
for a meaningful order, for example the order of specimen collection. A
cluster near the end of a file alone cannot establish patient dropout.

`mcarTest = TRUE` adds an explanation of why one variable cannot support
Little’s MCAR test. For that test use
`dataquality(check_missing = TRUE)` with 2–53 eligible numeric
measurements selected. **Test N** counts rows with at least one observed
eligible measurement. The descriptive summary retains all rows. Within
the test rows, the calculation cannot handle more than 31 incomplete
measurements or a row missing all 31 incomplete measurements. A small
p-value is evidence against MCAR under the test assumptions. A large one
does not prove MCAR. The test does not distinguish MAR from MNAR. In
these simulations the mechanism is known because we explicitly generated
it.

#### **Missing Completely at Random (MCAR)**

``` r

# Simulate MCAR scenario
set.seed(123)
n <- 200
data_mcar <- data.frame(
  patient_id = 1:n,
  measurement = rnorm(n, 50, 10),
  outcome = rnorm(n, 100, 20)
)

# Introduce random missing data (MCAR)
missing_indices <- sample(1:n, 20) # 10% random missing
data_mcar$measurement[missing_indices] <- NA

# Assess quality
mcar_quality <- checkdata(
  data = data_mcar,
  var = "measurement",
  showPatterns = TRUE
)

print("MCAR Pattern Assessment:")
print(mcar_quality$patterns)
```

#### **Missing at Random (MAR)**

``` r

# Simulate MAR scenario (missing depends on observed variables)
data_mar <- data.frame(
  patient_id = 1:200,
  age = sample(20:80, 200, replace = TRUE),
  measurement = rnorm(200, 50, 10)
)

# Missing more likely in older patients (MAR)
missing_prob <- plogis((data_mar$age - 60) / 10) # Higher prob for older patients
missing_mar <- rbinom(200, 1, missing_prob)
data_mar$measurement[missing_mar == 1] <- NA

# Assess pattern
mar_quality <- checkdata(
  data = data_mar,
  var = "measurement",
  showPatterns = TRUE
)
```

#### **Missing Not at Random (MNAR)**

``` r

# Simulate MNAR scenario (missing depends on unobserved value)
data_mnar <- data.frame(
  patient_id = 1:200,
  measurement = rnorm(200, 50, 10)
)

# High values more likely to be missing (MNAR)
missing_prob_mnar <- plogis((data_mnar$measurement - 60) / 5)
missing_mnar <- rbinom(200, 1, missing_prob_mnar)
data_mnar$measurement[missing_mnar == 1] <- NA

# The output shows the amount of missingness, not its mechanism
mnar_quality <- checkdata(
  data = data_mnar,
  var = "measurement",
  showPatterns = TRUE
)
```

### Outlier Detection and Clinical Validation

#### **Statistical vs. Clinical Outliers**

``` r

# Create a dataset with deliberately extreme observations
set.seed(124)
outlier_demo <- data.frame(
  patient_id = 1:100,
  # Normal values with statistical outliers
  lab_value = c(rnorm(95, 50, 5), c(80, 85, 20, 15, 90)), # Five inserted values to inspect
  # Clinical context matters
  age = c(sample(30:70, 95, replace = TRUE), c(25, 28, 75, 78, 82)) # Extreme but plausible ages
)

# Assess both variables
lab_outliers <- checkdata(data = outlier_demo, var = "lab_value", showOutliers = TRUE)
age_outliers <- checkdata(data = outlier_demo, var = "age", showOutliers = TRUE)

# Compare outlier patterns
print("Laboratory Value Outliers:")
print(lab_outliers$outliers)

print("\nAge Outliers:")
print(age_outliers$outliers)
```

**Clinical Outlier Validation Checklist:** - ✓ **Biological
Plausibility**: Is the value physiologically possible? - ✓ **Clinical
Context**: Does it fit the patient’s condition? - ✓ **Measurement
Method**: Could technique explain extreme values? - ✓ **Data Entry**:
Check for transcription errors - ✓ **Patient Factors**: Consider unique
patient characteristics

## Specialized Clinical Applications

### Biomarker Data Quality Assessment

#### **Precision Medicine Requirements**

``` r

# Simulate two overlapping distributions for a teaching example
set.seed(125)
biomarker_data <- data.frame(
  patient_id = paste0("BM", sprintf("%03d", 1:150)),
  her2_expression = c(
    # Lower-expression subgroup
    rlnorm(120, meanlog = 1.5, sdlog = 0.8),
    # Higher-expression subgroup
    rlnorm(30, meanlog = 3.2, sdlog = 0.6)
  ),
  pdl1_percentage = pmax(0, pmin(100, rnorm(150, 25, 20))) # Bounded 0-100%
)

# Assess biomarker quality
her2_quality <- checkdata(
  data = biomarker_data,
  var = "her2_expression",
  showOutliers = TRUE,
  showDistribution = TRUE
)

pdl1_quality <- checkdata(
  data = biomarker_data,
  var = "pdl1_percentage",
  showOutliers = TRUE,
  showDistribution = TRUE
)

print("HER2 Expression Quality:")
print(her2_quality$qualityText)

print("\nPD-L1 Percentage Quality:")
print(pdl1_quality$qualityText)
```

**Points to Check for Biomarker Data (context dependent):** -
**Coefficient of Variation**: The value reported here is between-patient
spread, not assay precision - **Missing Data**: Report the proportion
and the reason - **Range Validation**: Biologically meaningful bounds -
**Outlier Investigation**: Essential for clinical decisions

### Clinical Trial Data Monitoring

#### **Review of a trial snapshot**

``` r

# Simulate ongoing clinical trial data
set.seed(126)
trial_data <- data.frame(
  patient_id = paste0("CT", sprintf("%03d", 1:75)),
  enrollment_date = seq(as.Date("2024-01-01"), as.Date("2024-03-15"), length.out = 75),
  primary_endpoint = c(
    rnorm(60, 2.5, 1.2), # Most patients
    rep(NA, 10), # Recent enrollments, not yet assessed
    c(8.5, -2.1, 15.3, 0.1, 9.8) # Some outliers
  ),
  safety_score = sample(0:4, 75, replace = TRUE, prob = c(0.4, 0.3, 0.2, 0.08, 0.02))
)

# Monitor primary endpoint quality
endpoint_quality <- checkdata(
  data = trial_data,
  var = "primary_endpoint",
  showOutliers = TRUE,
  showPatterns = TRUE
)

print("Clinical Trial Data Quality Monitoring:")
print(endpoint_quality$qualityText)

# Compare blanks to a local review threshold. Check which visits are due
# before interpreting the proportion as incomplete ascertainment.
missing_pct <- 100 * sum(is.na(trial_data$primary_endpoint)) / nrow(trial_data)
if (missing_pct > 10) {
  cat("⚠️  WARNING: Missing data exceeds 10% - investigate data collection procedures\n")
}
```

### Pharmacovigilance Data Quality

#### **Adverse Event Reporting Quality**

``` r

# Simulate adverse event data
set.seed(127)
ae_data <- data.frame(
  patient_id = paste0("AE", sprintf("%03d", 1:200)),
  severity_score = ordered(sample(1:5, 200, replace = TRUE,
                                  prob = c(0.4, 0.3, 0.2, 0.08, 0.02))),
  onset_days = c(
    sample(1:30, 160, replace = TRUE), # Normal onset times
    c(rep(NA, 25)), # Missing onset times
    c(365, 400, 500, -5, -10, 0, 2000, 1500, 750, 800, 1200, 850, 900, 950, 1100) # Some problematic values
  ),
  recovery_status = factor(
    sample(c("Recovered", "Recovering", "Not Recovered", "Unknown"),
      200,
      replace = TRUE, prob = c(0.6, 0.2, 0.1, 0.1)
    )
  )
)

# Assess adverse event data quality
severity_quality <- checkdata(data = ae_data, var = "severity_score")
onset_quality <- checkdata(data = ae_data, var = "onset_days", showOutliers = TRUE)

print("Adverse Event Severity Quality:")
print(severity_quality$qualityText)

print("\nOnset Time Quality:")
print(onset_quality$qualityText)
```

## Data Quality Remediation Strategies

### Missing Data Handling

#### Compare missingness across participants

A small overall percentage can hide important differences. In the MAR
simulation above, older participants are more likely to lack a
measurement. Compare the age distribution before and after restricting
the analysis to participants with measurements.

``` r

with(data_mar, table(age >= 60, missing = is.na(measurement)))
with(data_mar, c(mean_age_all = mean(age),
                 mean_age_observed = mean(age[!is.na(measurement)])))
```

The age split illustrates this simulation only. For an actual study,
review the reasons for missing data, the target quantity and which
variables predict missingness. Describe assumptions for a complete-case,
likelihood-based or imputation analysis and assess sensitivity to
plausible departures. No missingness percentage selects an analysis
method automatically.

### Outlier Management Strategies

#### **Clinical Outlier Decision Framework**

Use the original row identifier and the recorded value to trace a flag.
An extreme value may be genuine. Check the source record and unit before
making a correction, and keep an audit trail.

``` r

review <- outlier_demo[c("patient_id", "lab_value")]
review$source_checked <- FALSE
review$decision <- NA_character_
review$reason <- NA_character_
lab_outliers$outliers$asDF
```

Record the outcome of each review. Correct verified entry errors, retain
genuine observations, and document unresolved discrepancies. If
conclusions depend on an influential record, compare the planned
analysis with a suitable sensitivity analysis. A severity label alone
cannot justify exclusion.

## Quality Assurance Implementation

### Standard Operating Procedures

#### **Clinical Research Data Quality SOP**

**Phase 1: Pre-Analysis Quality Check** ✓ - \[ \] All primary variables
assessed for completeness - \[ \] Missing data patterns documented and
explained - \[ \] Outliers identified and clinically validated - \[ \]
Distribution assumptions verified - \[ \] Component penalties reviewed,
including any flags for grade A variables

**Phase 2: Interim Quality Monitoring** ✓ - \[ \] Weekly quality
assessments for ongoing studies - \[ \] Real-time outlier flagging
system implemented - \[ \] Missing data trends monitored - \[ \] Quality
metrics dashboard maintained - \[ \] Escalation procedures for Grade D
data

**Phase 3: Final Quality Review** ✓ - \[ \] Comprehensive quality report
generated - \[ \] Outstanding queries resolved or documented at every
grade - \[ \] Sensitivity analyses performed where appropriate - \[ \]
Quality assessment archived with study data - \[ \] Regulatory
compliance verified

### Automated Quality Monitoring

#### **Quality Dashboard**

This dashboard reports counts for a set of variables. It keeps the
`checkdata` grade separate from study-specific decisions. The number of
participants available for a joint analysis may be smaller than the
number observed for any one measurement.

``` r

create_quality_dashboard <- function(data, key_variables) {
  selected <- data[key_variables]
  data.frame(
    variable = names(selected),
    observed = colSums(!is.na(selected)),
    missing = colSums(is.na(selected)),
    missing_pct = 100 * colMeans(is.na(selected)),
    distinct_observed = vapply(selected, function(x) {
      length(unique(x[!is.na(x)]))
    }, integer(1)),
    row.names = NULL
  )
}

create_quality_dashboard(coded, key_variables)
sum(complete.cases(coded[key_variables]))
```

## Regulatory Context

ICH E6 (Good Clinical Practice) and related guidance require that trial
data are attributable, legible, contemporaneous, original, accurate and
complete (ALCOA+), and that data-quality management is documented. They
do not define numeric limits for missing data or outlier rates. The
checks in this guide can support that documentation; they are not a
compliance assessment, and a good grade does not make a dataset
compliant.

## Troubleshooting Common Issues

### Data Quality Problem Resolution

#### **High Missing Data Rate**

**Problem**: \>20% missing data in primary endpoint **Root Causes**: -
Systematic measurement failures - Patient dropout patterns - Data
collection protocol issues - Technical measurement problems

**Resolution Strategy**:

``` r

# Systematic approach to missing data investigation
investigate_missing_data <- function(data, variable) {
  cat("🔍 MISSING DATA INVESTIGATION PROTOCOL\n")
  cat("=" %&% rep("=", 40) %&% "\n")

  missing_indices <- which(is.na(data[[variable]]))
  missing_pct <- 100 * length(missing_indices) / nrow(data)

  cat("Variable:", variable, "\n")
  cat("Missing count:", length(missing_indices), "\n")
  cat("Missing percentage:", round(missing_pct, 1), "%\n\n")

  # Step 1: Pattern analysis
  cat("STEP 1: MISSING DATA PATTERN ANALYSIS\n")
  cat("-" %&% rep("-", 35) %&% "\n")

  cat("Check eligibility, scheduled visits and the reasons for absent values.\n")

  # Step 2: Temporal pattern check (if date variable available)
  if ("SurgeryDate" %in% names(data) || "LastFollowUpDate" %in% names(data)) {
    cat("\nSTEP 2: TEMPORAL PATTERN ANALYSIS\n")
    cat("-" %&% rep("-", 30) %&% "\n")
    cat("   Recommendation: Plot missing data over time\n")
    cat("   Look for: Equipment failures, staff changes, protocol amendments\n")
  }

  # Step 3: Subgroup analysis
  cat("\nSTEP 3: SUBGROUP MISSING DATA ANALYSIS\n")
  cat("-" %&% rep("-", 35) %&% "\n")

  if ("Group" %in% names(data)) {
    group_missing <- aggregate(is.na(data[[variable]]),
      by = list(Group = data$Group),
      FUN = function(x) 100 * mean(x)
    )
    names(group_missing)[2] <- "Missing_Pct"

    cat("Missing data by group:\n")
    print(group_missing)

    max_diff <- max(group_missing$Missing_Pct) - min(group_missing$Missing_Pct)
    if (max_diff > 10) {
      cat("⚠️  WARNING: Difference exceeds 10 percentage points\n")
      cat("   Potential differential missing data mechanisms\n")
    }
  }

  # Step 4: Recommendations
  cat("\nSTEP 4: RECOMMENDED ACTIONS\n")
  cat("-" %&% rep("-", 25) %&% "\n")

  cat("Document the source and possible impact of missing values.\n")
  cat("Investigate collection issues with the responsible study team.\n")
}

# Example investigation
investigate_missing_data(histopathology, "MeasurementA")
```

#### **Systematic Outlier Patterns**

**Problem**: Multiple extreme values suggesting measurement issues
**Solution Framework**:

``` r

# Systematic outlier investigation protocol
investigate_outlier_patterns <- function(data, variable) {
  cat("🎯 OUTLIER PATTERN INVESTIGATION\n")
  cat("=" %&% rep("=", 35) %&% "\n")

  x <- data[[variable]]
  stopifnot(is.numeric(x))
  rows <- which(is.finite(x))
  if (length(rows) < 11L || sd(x[rows]) == 0) {
    message("No usable |z| > 3 screen for this selection.")
    return(invisible(NULL))
  }
  z <- as.numeric(scale(x[rows]))
  review <- data.frame(row = rows, value = x[rows], z = z)
  review[abs(z) > 3, , drop = FALSE]
}

# Example outlier investigation
investigate_outlier_patterns(histopathology, "MeasurementA")
```

This last example uses a single Z-score rule so that the original row
numbers can be checked directly. `checkdata` also evaluates IQR and
modified Z when possible. Similar counts across methods need not
identify the same rows.

## Advanced Quality Assessment Topics

### Comparing variables without a composite score

A low fraction of unique values may be expected for a stage code, while
identifiers usually need to be unique at a specified level such as
patient or specimen. Neither the fraction of unique values nor the
spread between patients estimates assay precision. Compare each variable
with its own data dictionary, and keep the underlying metrics visible.

``` r

create_quality_dashboard(coded, c("ID", "Grade_Level", "MeasurementA"))
```

## Conclusion

Data quality assessment represents the critical foundation of reliable
clinical research and evidence-based medicine. When properly implemented
with systematic evaluation procedures and clinical interpretation, it
can:

### Key Benefits

1.  **Research integrity** — Record the checks and decisions needed to
    reproduce the analysis
2.  **Source verification** — Identify records requiring clinical review
3.  **Regulatory Readiness**: Document data quality as part of study
    quality management
4.  **Resource Optimization**: Focus data cleaning efforts where most
    needed
5.  **Publication Quality**: Enhance credibility of research findings

### Success Factors

1.  **Systematic Assessment**: Regular quality evaluation throughout
    data lifecycle
2.  **Clinical Context**: Integration with medical knowledge and
    clinical judgment
3.  Review collection patterns throughout the study
4.  **Documentation Standards**: Comprehensive quality audit trails
5.  **Continuous Improvement**: Learning from quality issues to prevent
    recurrence

### Implementation Recommendations

- **Establish Quality Standards**: Define acceptable quality thresholds
  for your research context
- **Automate Monitoring**: Implement real-time quality dashboards for
  ongoing studies
- **Train Staff**: Ensure all team members understand quality assessment
  principles
- **Document Procedures**: Create standard operating procedures for
  quality assessment
- **Regular Audits**: Conduct periodic comprehensive quality reviews

### Future Directions

- **AI-Driven Quality Assessment**: Machine learning algorithms for
  pattern detection
- **Real-Time Monitoring**: Continuous quality assessment during data
  collection
- **Predictive Quality Models**: Early warning systems for quality
  deterioration
- **Standardized Frameworks**: Industry-wide quality assessment
  standards
- **Integration with EHR**: Seamless quality assessment in clinical
  practice

The current analysis screens one selected variable at a time. The future
directions above would require separate tools or development.

------------------------------------------------------------------------

*This guide demonstrates single-variable data quality assessment in the
ClinicoPathDescriptives module, providing users with the theoretical
foundation, practical skills, and professional standards needed for
effective clinical research data management and quality assurance.*
