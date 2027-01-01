# Data Quality Assessment - Enhanced Visual Analysis with visdat Integration

## Introduction to Enhanced Data Quality Assessment

**Multi-Variable Visual Quality** (`dataquality` in R) reports missing
values, repeated entries, constant and high-cardinality variables,
IQR-based outlier counts and the number of complete rows. Its options
include Little’s MCAR test and three plots from the `visdat` package.

### Why Enhanced Data Quality Assessment?

#### **Clinical Research Requirements**

- **Data Review**: Document missingness, duplicates, and data types
  before analysis
- Verify units, measurement methods and data definitions against study
  records
- **Research Integrity**: Validate data before statistical analysis
- **Publication Quality**: Enhance credibility of research findings

#### **Advanced Features**

- **Visual Data Exploration**: Integration with visdat for comprehensive
  visual analysis
- **Multiple Analysis Types**: Missing patterns, duplicates,
  completeness analysis
- **Flexible Configuration**: Customizable thresholds and analysis
  options
- **Narrative Output**: Plain-language summary, recommended actions, and
  optional explanations

### What Makes dataquality Different?

#### **Unique Capabilities**

1.  **visdat Integration**: Data overview, missing-pattern, and
    data-type plots
2.  **Clinical Context**: Designed specifically for medical research
    workflows
3.  **Comprehensive Analysis**: Combined statistical and visual
    assessment
4.  **Flexible Outputs**: A per-variable summary table plus text panels

#### **Analysis Types Available**

Each visualization is a separate boolean switch - there is no single
“analysis type” selector. Turn on as many as you need:

- **Data Overview** (`plot_data_overview`, uses `vis_dat`): Variable
  types and missing value patterns
- **Missing Patterns** (`plot_missing_patterns`, uses `vis_miss`):
  Missing value clustering and relationships
- **Data Types** (`plot_data_types`, uses `vis_guess`): Automatic type
  detection and validation
- **Comprehensive Analysis**: enable all three switches together

> **Not available:** a value-expectation plot (`vis_expect`) is not part
> of this analysis.

## Getting Started

### Load Required Libraries and Data

``` r

library(ClinicoPathDescriptives)
library(dplyr)
library(knitr)

# Load clinical research datasets
data("histopathology")
data("treatmentResponse")

# Represent ordered or categorical codes as categories for this quality screen.
# Otherwise the numeric codes may be included in the IQR and MCAR calculations.
histopathology$Grade <- factor(histopathology$Grade)
histopathology$TStage <- factor(histopathology$TStage)

# Display overview of available datasets
cat("📊 Clinical Research Datasets Available:\n")
```

    ## 📊 Clinical Research Datasets Available:

``` r

cat("   - histopathology: Pathological research data (", nrow(histopathology), " patients)\n")
```

    ##    - histopathology: Pathological research data ( 250  patients)

``` r

if(exists("treatmentResponse")) {
  cat("   - treatmentResponse: Treatment outcome data (", nrow(treatmentResponse), " patients)\n")
}
```

    ##    - treatmentResponse: Treatment outcome data ( 250  patients)

### Basic Data Quality Workflow

The enhanced data quality assessment workflow follows these systematic
steps:

1.  **Variable Selection**: Choose variables for quality assessment
    (`vars`)
2.  **Analysis Configuration**: Enable `check_duplicates`,
    `check_missing`, `row_level_duplicates`
3.  **Visual Analysis**: Switch on any of `plot_data_overview`,
    `plot_missing_patterns`, `plot_data_types`
4.  **Threshold Setting**: Configure `missing_threshold_visual` (default
    `10` percent)
5.  **Narrative Output**: Toggle `showSummary`, `showRecommendations`,
    `showExplanations`
6.  **Execution**: Run comprehensive quality assessment
7.  **Interpretation**: Review results and recommendations

### Try the saved example

Open `dataquality_test.omv` in the Data Library. The example selects the
full set of columns and enables all three plots, detailed missingness,
duplicate detection and educational explanations. Find
`psa_moderate_missing` and change **Missing-data flag threshold** from
10% to 25%. The missing-value count stays at 30 of 205 (14.6%). This
column exceeds 10% but falls below 25%. The 62 missing entries in
`biomarker_high_missing` (30.2%) exceed both thresholds.

Now restrict the selection to `age_perfect`, `tumor_size_low_missing`
and `psa_moderate_missing`. Compare the complete-case count before and
after the change. It increases from 21 to 167 of 205 rows. A row must be
observed on **all selected columns** to count as complete. The analysis
does not remove incomplete rows from the per-column summaries.

## Core Examples and Applications

### Example 1: Basic Data Quality Assessment

Starting with a simple quality assessment of core clinical variables.

``` r

# Basic data quality assessment
basic_quality <- dataquality(
  data = histopathology,
  vars = c("Age", "Sex", "Grade"),
  check_duplicates = TRUE,
  check_missing = TRUE,
  row_level_duplicates = FALSE,  # FALSE = duplicate VALUES within each variable
  plot_data_overview = FALSE,   # Start without any visual analysis
  plot_missing_patterns = FALSE,
  plot_data_types = FALSE,
  missing_threshold_visual = 10
)

# View basic quality results
print("📋 Basic Data Quality Assessment:")
print("================================")
basic_quality$text
```

**Expected Results:** - Missing data analysis for Age, Sex, and Grade
variables - Duplicate value detection within each variable - Data
completeness summary - Recommendations based on quality findings

The per-variable figures are also available as a data frame:
`basic_quality$qualitySummary$asDF` (percentage columns are stored as
proportions).

A duplicate value is a repeat after the first occurrence within a
column. Missing entries are excluded from the denominator. For example,
among `A, A, B, NA`, one of three observed values is a repeat. Matching
ages or treatment labels are often expected. Recode empty strings,
whitespace and sentinel codes explicitly if they represent missing
values in your study.

The IQR screen uses 1.5 × IQR fences for numeric columns with more than
ten observed values. Where a varying column has zero IQR the count is
withheld. The outlier percentage uses the observed values for that
column. A constant flag means exactly one distinct observed value. The
high-cardinality flag applies to factor or text columns with more than
50 distinct values and more than half as many distinct values as
observations.

### Example 2: Enhanced Visual Data Quality Assessment

Using visdat integration for comprehensive visual analysis.

``` r

# Enhanced visual data quality assessment
visual_quality <- dataquality(
  data = histopathology,
  vars = c("Age", "Sex", "Grade", "TStage", "LVI", "PNI"),
  check_duplicates = TRUE,
  check_missing = TRUE,
  row_level_duplicates = FALSE,
  plot_data_overview = TRUE,     # Data overview visualization (vis_dat)
  missing_threshold_visual = 5   # Highlight variables with >5% missing
)

# View visual quality results
print("👁️ Visual Data Quality Assessment:")
print("=================================")
print("Text Summary:")
visual_quality$text

print("\nVisual Analysis:")
visual_quality$plotDataOverview
```

**Visual Analysis Benefits:** - **Pattern Recognition**: Identify
systematic missing data patterns - **Type Validation**: Verify variable
types match expectations - **Missing Clustering**: See whether missing
values cluster in particular rows or variables - **Quality Overview**:
Comprehensive visual summary of data structure

### Example 3: Missing Data Pattern Analysis

Focused analysis of missing data patterns using vis_miss.

``` r

# Missing data pattern analysis
missing_analysis <- dataquality(
  data = histopathology,
  vars = c("Age", "Grade", "TStage", "MeasurementA", "MeasurementB"),
  check_duplicates = FALSE,  # Focus on missing data
  check_missing = TRUE,
  plot_missing_patterns = TRUE,   # Missing pattern visualization (vis_miss)
  missing_threshold_visual = 10
)

# Examine missing data insights
print("🔍 Missing Data Pattern Analysis:")
print("=================================")
missing_analysis$text
missing_analysis$plotMissingPatterns
```

Read the count and percentage for each variable. A flag appears above
`missing_threshold_visual`. The case-level summary counts missing
entries per row. The pattern plot shows where these entries occur.

#### Which records contribute to the test?

Little’s test uses every row with at least one observed, eligible
numeric measurement. **Test N** reports this count alongside the total.
A row with only categorical entries still contributes to descriptive
missingness. A complete case requires every selected variable to be
observed.

``` r

set.seed(1711)
panel <- data.frame(x = rnorm(90), y = rnorm(90))
panel$y[31:60] <- NA
panel$x[61:90] <- NA
panel <- rbind(panel, data.frame(x = rep(NA_real_, 10), y = NA_real_))

review <- dataquality(data = panel, vars = c("x", "y"), check_missing = TRUE)
review$qualitySummary$asDF
```

    ##     variable    type   n missing missing_pct unique dup_pct constant high_card
    ## "x"        x numeric 100      40         0.4     60       0       No        No
    ## "y"        y numeric 100      40         0.4     60       0       No        No
    ##     outliers outlier_pct
    ## "x"        0  0.00000000
    ## "y"        1  0.01666667

The 100 records include 30 complete cases, 60 with one measurement and
10 with neither. Each variable has 40 missing values. Little’s test uses
90 records. A small p-value weighs against missing completely at random
under the model assumptions. A large p-value cannot establish MCAR. The
test cannot distinguish MAR from MNAR.

#### When to interpret Little’s test

Use a prespecified group of **2–53 varying numeric measurements** with
independent rows. Omit identifiers and numeric codes for categories. The
test fits a multivariate normal model. Inadequate overlap between
measurements, collinearity or too little information in the missingness
patterns can prevent a result. Check the reason shown in the output.

Little’s test groups records by which measurements are missing. The
analysis moves incomplete columns first for this calculation. With 33
measurements and two incomplete columns, the test therefore uses all 33
regardless of where the two columns occur. The calculation cannot encode
more than 31 incomplete columns or a row missing all 31. In those cases
the report explains why the test was withheld. A smaller panel answers a
question about **only that panel**. Choose it before viewing the
p-values. Check how missingness relates to site, visit, treatment and
follow-up. Neither a plot nor a test can identify the reason a
measurement was missed.

### Example 4: Data Type Validation

Using vis_guess for automatic data type detection and validation.

``` r

# Data type validation analysis
type_validation <- dataquality(
  data = histopathology,
  vars = c("Age", "Sex", "Grade", "OverallTime", "Death"),
  check_duplicates = FALSE,
  check_missing = FALSE,
  row_level_duplicates = FALSE,
  plot_data_types = TRUE,      # Type detection visualization (vis_guess)
  missing_threshold_visual = 15
)

# Review type validation results
print("🔢 Data Type Validation Analysis:")
print("================================")
type_validation$text
type_validation$plotDataTypes
```

**Type Validation Applications:** - **Import Verification**: Confirm
data imported with correct types - **Analysis Readiness**: Ensure
variables are analysis-ready - **Error Detection**: Identify unexpected
type conversions - **Documentation**: Create type validation reports

### Example 5: Comprehensive Quality Assessment

Complete data quality assessment using all analysis types.

``` r

# Comprehensive data quality assessment
comprehensive_quality <- dataquality(
  data = histopathology,
  vars = c("Age", "Sex", "Grade", "TStage", "LVI", "PNI", "OverallTime", "Death"),
  check_duplicates = TRUE,
  check_missing = TRUE,
  row_level_duplicates = TRUE,
  plot_data_overview = TRUE,     # All three visual analyses
  plot_missing_patterns = TRUE,
  plot_data_types = TRUE,
  missing_threshold_visual = 5,
  showSummary = TRUE,
  showRecommendations = TRUE,
  showExplanations = TRUE        # Add the educational notes
)

# Review comprehensive results
print("📊 Comprehensive Data Quality Assessment:")
print("=======================================")
print("Quality Summary:")
comprehensive_quality$text
comprehensive_quality$summary
comprehensive_quality$recommendations
comprehensive_quality$explanations

print("\nVisual Analysis Suite:")
comprehensive_quality$plotDataOverview
comprehensive_quality$plotMissingPatterns
comprehensive_quality$plotDataTypes
```

**Comprehensive Benefits:** - A combined view of selected variables and
missingness patterns - **Integrated Analysis**: Statistical and visual
assessment combined - **Documentation**: Tables, text panels, and plots
are saved with the jamovi file

With **Compare whole rows** selected, each repeated combination after
the first counts once. Numeric `NA` and `NaN` match as missing values. A
literal text label such as `"NA"` remains a recorded category unless you
declare it missing. Value-level duplicate counts exclude missing
observations.

Two patients can share a pattern and one patient can have several
visits. Check the study key, such as patient plus visit, before
interpreting matches. Including a unique row number can hide otherwise
identical records. Preserve distinct visits and specimens. Merge only
confirmed duplicate entries under a documented reconciliation rule.

## Advanced Configuration Options

### Visual Analysis Types

#### **Data Overview (`plot_data_overview`, vis_dat)**

``` r

# Data overview configuration
overview_config <- dataquality(
  data = histopathology,
  vars = c("Age", "Sex", "Grade", "TStage"),
  plot_data_overview = TRUE,
  missing_threshold_visual = 10
)
```

**Use Cases:** - Initial data exploration - Variable type verification -
Overall data structure assessment - Missing data overview

#### **Missing Patterns (`plot_missing_patterns`, vis_miss)**

``` r

# Missing pattern configuration
missing_config <- dataquality(
  data = histopathology,
  vars = c("MeasurementA", "MeasurementB", "OverallTime"),
  plot_missing_patterns = TRUE,
  missing_threshold_visual = 5  # Stricter threshold for missing data
)
```

**Use Cases:** - Missing data mechanism investigation - Pattern
clustering analysis - Systematic missingness detection - Imputation
planning

#### **Type Detection (`plot_data_types`, vis_guess)**

``` r

# Type detection configuration
type_config <- dataquality(
  data = histopathology,
  vars = c("Age", "Sex", "Grade", "Death"),
  plot_data_types = TRUE,
  missing_threshold_visual = 15
)
```

**Use Cases:** - Data import validation - Type conversion verification -
Analysis preparation - Error detection

The plot classifies each cell from its printed text. In a column coded
F/M or T/F the F and T cells are therefore shown as logical, and decimal
values that happen to be whole numbers are shown as integer. Stripes of
this kind within one column are expected and do not indicate corrupted
data; the output carries the same note.

#### **Value Expectations (vis_expect) - not available**

A value-expectation plot is **not available** in `dataquality`; there is
no option for it.

Use `plot_data_overview` together with the `checkdata` analysis, which
reports outliers and optional clinical plausibility checks for a single
variable:

``` r

# Closest currently-available equivalent
expect_config <- dataquality(
  data = histopathology,
  vars = c("Age", "OverallTime"),
  plot_data_overview = TRUE,
  missing_threshold_visual = 10
)

# Range / outlier checking for one variable at a time
checkdata(
  data = histopathology,
  var = "Age",
  showOutliers = TRUE,
  clinicalValidation = TRUE
)
```

### Missing Data Threshold Configuration

#### **Threshold Selection Guidelines**

``` r

# Conservative threshold (highlight variables with >2% missing)
conservative_analysis <- dataquality(
  data = histopathology,
  vars = c("Age", "Sex", "Grade"),
  plot_missing_patterns = TRUE,
  missing_threshold_visual = 2  # Very strict
)

# Standard threshold (highlight variables with >10% missing)
standard_analysis <- dataquality(
  data = histopathology,
  vars = c("Age", "Sex", "Grade"),
  plot_missing_patterns = TRUE,
  missing_threshold_visual = 10  # The default
)

# Permissive threshold (highlight variables with >25% missing)
permissive_analysis <- dataquality(
  data = histopathology,
  vars = c("Age", "Sex", "Grade"),
  plot_missing_patterns = TRUE,
  missing_threshold_visual = 25  # Lenient
)
```

The flag is triggered **above** the chosen percentage. A separate
warning can still appear above 50% missing. These are prompts for
review. No single percentage determines whether a complete-case analysis
or imputation is appropriate. State which participants were eligible for
each measurement and which assumptions support the planned analysis.

### Narrative Output Options

There is **no `export_plots` option**. Plots are exported the usual
jamovi way - right-click a plot and choose an image format, or save the
whole output. What you *can* control is how much written interpretation
accompanies the numbers:

``` r

# Full narrative configuration
narrative_analysis <- dataquality(
  data = histopathology,
  vars = c("Age", "Sex", "Grade", "TStage"),
  check_duplicates = TRUE,
  check_missing = TRUE,
  row_level_duplicates = FALSE,
  plot_data_overview = TRUE,
  plot_missing_patterns = TRUE,
  plot_data_types = TRUE,
  missing_threshold_visual = 10,
  showSummary = TRUE,          # default TRUE  - plain-language summary
  showRecommendations = TRUE,  # default TRUE  - concrete next actions
  showExplanations = TRUE      # default FALSE - educational notes on the metrics
)

narrative_analysis$summary
narrative_analysis$recommendations
narrative_analysis$explanations
```

**Narrative outputs:** - `summary`: a concise plain-language statement
of the quality issues found - `recommendations`: specific actions for
the issues identified - `explanations`: what each quality metric and
test means (off by default)

## Clinical Research Applications

### Biomarker Data Quality Assessment

#### **Precision Medicine Requirements**

``` r

# Create biomarker test data (simulated for demonstration)
set.seed(123)
biomarker_data <- data.frame(
  patient_id = paste0("BM", sprintf("%03d", 1:100)),
  her2_expression = c(
    # Simulated lower-expression subgroup
    rlnorm(80, meanlog = 1.5, sdlog = 0.8),
    # Simulated higher-expression subgroup
    rlnorm(20, meanlog = 3.2, sdlog = 0.6)
  ),
  pdl1_percentage = pmax(0, pmin(100, rnorm(100, 25, 20))),  # Bounded 0-100%
  response_status = factor(sample(c("Complete Response", "Partial Response", "Stable Disease", "Progressive Disease"), 
                                 100, replace = TRUE))
)

# Assess biomarker quality
biomarker_quality <- dataquality(
  data = biomarker_data,
  vars = c("her2_expression", "pdl1_percentage", "response_status"),
  check_duplicates = TRUE,
  check_missing = TRUE,
  row_level_duplicates = FALSE,
  plot_data_overview = TRUE,
  missing_threshold_visual = 5  # Strict for biomarkers
)

print("🧬 Biomarker Data Quality Assessment:")
biomarker_quality$text
biomarker_quality$plotDataOverview
```

**Points to Check for Biomarker Data** (acceptable limits depend on the
assay and the study protocol): - **Missing Data**: Proportion missing
per marker - **Range**: Values within biologically plausible and
assay-reportable bounds - **Outliers**: Verify flagged values against
source records before any exclusion

### Clinical Trial Data Monitoring

#### **Review of a Trial Snapshot**

``` r

# Simulate a snapshot of ongoing data collection
set.seed(124)
trial_data <- data.frame(
  patient_id = paste0("CT", sprintf("%03d", 1:75)),
  enrollment_date = seq(as.Date("2024-01-01"), as.Date("2024-03-15"), length.out = 75),
  primary_endpoint = c(
    rnorm(60, 2.5, 1.2),  # Most patients
    rep(NA, 10),          # Recent enrollments, not yet assessed
    c(8.5, -2.1, 15.3, 0.1, 9.8)  # Some outliers
  ),
  safety_score = factor(sample(0:4, 75, replace = TRUE, prob = c(0.4, 0.3, 0.2, 0.08, 0.02))),
  treatment_group = factor(sample(c("Treatment", "Control"), 75, replace = TRUE))
)

# Monitor trial data quality
trial_quality <- dataquality(
  data = trial_data,
  vars = c("primary_endpoint", "safety_score", "treatment_group"),
  check_duplicates = FALSE,  # Repeated endpoint values are expected
  check_missing = TRUE,
  plot_missing_patterns = TRUE,  # Focus on missing patterns
  missing_threshold_visual = 10
)

print("🏥 Clinical Trial Data Quality Monitoring:")
trial_quality$text
trial_quality$plotMissingPatterns

# Compare all blank entries with this example’s threshold. Check separately
# which measurements are already due and which are still scheduled.
missing_pct <- 100 * sum(is.na(trial_data$primary_endpoint)) / nrow(trial_data)
if (missing_pct > 10) {
  cat("⚠️  WARNING: Missing data exceeds 10% - investigate data collection procedures\n")
} else {
  cat("✅ Missing data within the study threshold\n")
}
```

### Pharmacovigilance Data Quality

#### **Adverse Event Reporting Quality**

``` r

# Simulate adverse event data
set.seed(125)
ae_data <- data.frame(
  patient_id = paste0("AE", sprintf("%03d", 1:150)),
  severity_score = factor(sample(1:5, 150, replace = TRUE, prob = c(0.4, 0.3, 0.2, 0.08, 0.02))),
  onset_days = c(
    sample(1:30, 120, replace = TRUE),  # Normal onset times
    rep(NA, 20),                       # Missing onset times
    c(365, 400, -5, 0, 2000, 1500, 750, 800, 1200, 950)  # Problematic values
  ),
  recovery_status = factor(
    sample(c("Recovered", "Recovering", "Not Recovered", "Unknown"), 
           150, replace = TRUE, prob = c(0.6, 0.2, 0.1, 0.1))
  )
)

# Assess adverse event data quality
ae_quality <- dataquality(
  data = ae_data,
  vars = c("severity_score", "onset_days", "recovery_status"),
  check_duplicates = TRUE,
  check_missing = TRUE,
  row_level_duplicates = FALSE,
  plot_data_overview = TRUE,      # Comprehensive analysis for safety
  plot_missing_patterns = TRUE,
  plot_data_types = TRUE,
  missing_threshold_visual = 15
)

print("⚠️ Pharmacovigilance Data Quality Assessment:")
ae_quality$text
ae_quality$plotDataOverview
ae_quality$plotMissingPatterns
ae_quality$plotDataTypes
```

## Quality Assurance Best Practices

### Data Quality Validation Workflow

#### **Pre-Analysis Quality Check**

The analysis functions capture `vars` unevaluated, so a variable that
holds column names must be injected with `!!` (as below) or passed
through [`do.call()`](https://rdrr.io/r/base/do.call.html); writing
`vars = primary_vars` would look for a column called `primary_vars`.

``` r

# Function for standardized pre-analysis quality assessment
perform_preanalysis_quality_check <- function(data, primary_vars, secondary_vars = NULL) {
  
  cat("📋 PRE-ANALYSIS QUALITY ASSESSMENT\n")
  cat("=================================\n")

  secondary_quality <- NULL

  # Primary variables quality assessment
  primary_quality <- dataquality(
    data = data,
    vars = !!primary_vars,
    check_duplicates = TRUE,
    check_missing = TRUE,
    row_level_duplicates = TRUE,
    plot_data_overview = TRUE,
    plot_missing_patterns = TRUE,
    plot_data_types = TRUE,
    missing_threshold_visual = 5  # Strict for primary variables
  )
  
  cat("PRIMARY VARIABLES ASSESSMENT:\n")
  cat("----------------------------\n")
  print(primary_quality$text)
  
  # Secondary variables if provided
  if (!is.null(secondary_vars)) {
    secondary_quality <- dataquality(
      data = data,
      vars = !!secondary_vars,
      check_duplicates = TRUE,
      check_missing = TRUE,
      row_level_duplicates = FALSE,
      plot_missing_patterns = TRUE,
      missing_threshold_visual = 15  # More lenient for secondary
    )
    
    cat("\nSECONDARY VARIABLES ASSESSMENT:\n")
    cat("------------------------------\n")
    print(secondary_quality$text)
  }
  
  return(list(primary = primary_quality, secondary = secondary_quality))
}

# Example usage
primary_vars <- c("Age", "Sex", "Grade", "TStage")
secondary_vars <- c("LVI", "PNI", "MeasurementA", "MeasurementB")

quality_results <- perform_preanalysis_quality_check(
  data = histopathology,
  primary_vars = primary_vars,
  secondary_vars = secondary_vars
)
```

#### **No Overall Grade**

`dataquality` does not assign a quality grade. It reports the figures
(missingness, duplicates, constant variables, outlier counts,
completeness) and flags variables above the missing-data threshold;
whether they are acceptable depends on the study. For a single variable,
the `checkdata` analysis reports a heuristic letter grade with its
penalty breakdown, which is a screening aid and not a validated quality
metric.

### Integration with jamovi Workflow

#### **Menu Navigation**

    jamovi → Exploration → ClinicoPath Data Quality → Multi-Variable Visual Quality

#### **Parameter Configuration in jamovi**

1.  **Variables**: Select variables for quality assessment
2.  **Duplicate detection**: `check_duplicates` - repeated values within
    each variable
3.  **Missing value analysis**: `check_missing` - detailed missing
    statistics
4.  **Compare whole rows**: `row_level_duplicates` - when on, look for
    duplicate *rows* across all selected variables instead of duplicate
    *values* within each variable (requires **Duplicate detection**.
    With one selected column this mode also counts repeated missing
    entries)
5.  **Data overview plot**: `plot_data_overview` (drawn with `vis_dat`)
6.  **Missing patterns plot**: `plot_missing_patterns` (drawn with
    `vis_miss`)
7.  **Data types plot**: `plot_data_types` (drawn with `vis_guess`)
8.  **Missing-data flag threshold (percent)**:
    `missing_threshold_visual` (0-100, default 10)
9.  **Plain-language summary / Action recommendations / Educational
    explanations**: `showSummary`, `showRecommendations`,
    `showExplanations`

#### **Interpreting jamovi Results**

- **Instructions Panel**: Guidance shown until variables are selected
- **Variable Quality Summary**: One row per variable with type, N,
  missing, unique values, duplicates, constant and high-cardinality
  flags, and IQR-based outlier counts
- **Visual Analysis Counts**: The counts behind the selected plots
  (`visualCounts` in R)
- **Data Quality Summary**: Missing-value, duplicate, and completeness
  details
- **Summary / Recommendations / Explanations**: Plain-language
  interpretation panels
- **Visual Results**: Plots showing data quality patterns

## Troubleshooting and Common Issues

### visdat Package Dependencies

#### **Installation Requirements**

``` r

# Verify installation
if (requireNamespace("visdat", quietly = TRUE)) {
  cat("✅ visdat package available - full visual analysis enabled\n")
} else {
  cat("⚠️  visdat package not available - visual analysis will show informative messages\n")
  cat("   Install with: install.packages('visdat')\n")
}
```

#### **Alternative Analysis Without visdat**

``` r

# Data quality assessment without visual analysis
no_visual_quality <- dataquality(
  data = histopathology,
  vars = c("Age", "Sex", "Grade"),
  check_duplicates = TRUE,
  check_missing = TRUE,
  row_level_duplicates = FALSE,
  plot_data_overview = FALSE,   # All three plot switches off
  plot_missing_patterns = FALSE,
  plot_data_types = FALSE,
  missing_threshold_visual = 10
)

print("📊 Data Quality Assessment (No Visual Analysis):")
no_visual_quality$text
```

### Performance Optimization

#### **Large Dataset Handling**

``` r

# Tips for large datasets (>1000 rows, >50 variables)
# The data types plot is not drawn above 200,000 cells (rows x variables);
# the other checks and plots still run.

# 1. Subset variables for initial assessment
key_vars <- c("Age", "Sex", "Grade", "TStage", "Death")
subset_quality <- dataquality(
  data = histopathology,
  vars = !!key_vars,  # Focus on key variables first (!! injects the names)
  check_duplicates = FALSE,  # Skip duplicates for speed
  check_missing = TRUE,
  row_level_duplicates = FALSE,
  plot_data_overview = TRUE,  # One plot is faster than all three
  missing_threshold_visual = 10
)

# 2. Preview large datasets on a sample. Verify counts again on the full data.
set.seed(2026)
if (nrow(histopathology) > 1000) {
  sample_data <- histopathology[sample(nrow(histopathology), 500), ]
  sample_quality <- dataquality(
    data = sample_data,
    vars = c("Age", "Sex", "Grade"),
    plot_data_overview = TRUE,
    plot_missing_patterns = TRUE,
    plot_data_types = TRUE,
    missing_threshold_visual = 10
  )
}
```

#### **Memory Management**

``` r

# Monitor memory usage during quality assessment
cat("Memory usage before analysis:", format(object.size(histopathology), units = "MB"), "\n")

# Perform analysis
quality_result <- dataquality(
  data = histopathology,
  vars = c("Age", "Sex", "Grade"),
  plot_data_overview = TRUE
)

# Clean up if needed
# rm(quality_result)
# gc()  # Garbage collection
```

## Advanced Integration Examples

### Integration with Other ClinicoPath Functions

#### **Quality Assessment Before crosstable Analysis**

``` r

# Step 1: Assess data quality
quality_check <- dataquality(
  data = histopathology,
  vars = c("Sex", "Grade", "Group"),
  check_duplicates = TRUE,
  check_missing = TRUE,
  plot_missing_patterns = TRUE
)

print("Quality assessment before crosstable analysis:")
quality_check$text

# Step 2: Inspect percentages (stored as proportions) and the study design.
quality_table <- quality_check$qualitySummary$asDF
quality_table[quality_table$missing_pct > 0.10, , drop = FALSE]

# Step 3: Describe the recorded categories by group.
crosstable_result <- crosstable(
  data = histopathology,
  vars = c("Sex", "Grade"),
  group = "Group"
)
crosstable_result
```

#### **Quality Assessment Before Survival Analysis**

``` r

# Assess survival analysis variables
survival_quality <- dataquality(
  data = histopathology,
  vars = c("OverallTime", "Death", "Grade", "TStage"),
  check_duplicates = TRUE,
  check_missing = TRUE,
  row_level_duplicates = TRUE,  # Look for duplicate rows across all four variables
  plot_data_overview = TRUE,
  missing_threshold_visual = 5  # Strict for survival endpoints
)

print("Survival analysis data quality:")
survival_quality$text
```

### Automated Quality Reporting

#### **Generate Quality Report**

``` r

# Function to generate automated quality report
generate_quality_report <- function(data, variables, report_title = "Data Quality Report") {
  
  cat("📊", report_title, "\n")
  cat(rep("=", nchar(report_title) + 4), "\n")
  cat("Generated on:", Sys.Date(), "\n")
  cat("Dataset:", deparse(substitute(data)), "\n")
  cat("Variables analyzed:", length(variables), "\n")
  cat("Observations:", nrow(data), "\n\n")
  
  # Comprehensive quality assessment
  quality_result <- dataquality(
    data = data,
    vars = !!variables,
    check_duplicates = TRUE,
    check_missing = TRUE,
    row_level_duplicates = TRUE,
    plot_data_overview = TRUE,
    plot_missing_patterns = TRUE,
    plot_data_types = TRUE,
    missing_threshold_visual = 10,
    showSummary = TRUE,
    showRecommendations = TRUE,
    showExplanations = TRUE
  )

  cat("QUALITY ASSESSMENT RESULTS:\n")
  cat("-------------------------\n")
  print(quality_result$text)
  print(quality_result$summary)
  print(quality_result$recommendations)

  cat("\nVISUAL ANALYSIS:\n")
  cat("---------------\n")
  print(quality_result$plotDataOverview)
  print(quality_result$plotMissingPatterns)
  print(quality_result$plotDataTypes)

  return(quality_result)
}

# Generate report for histopathology data
quality_report <- generate_quality_report(
  data = histopathology,
  variables = c("Age", "Sex", "Grade", "TStage", "LVI", "PNI"),
  report_title = "Histopathology Data Quality Report"
)
```

## Conclusion

The `dataquality` function combines a per-variable quality summary with
visdat-based plots, so that missingness, duplicates, data types, and
outlier counts can be reviewed together before analysis.

### Key Benefits

1.  **Comprehensive Analysis**: Statistical and visual assessment in one
    tool
2.  **Clinical Focus**: Designed specifically for medical research
    workflows
3.  **Visualization**: Data overview, missing-pattern, and data-type
    plots drawn with visdat
4.  **Flexible Configuration**: Customizable analysis options and
    thresholds
5.  **Export**: Plots and tables can be copied or exported from jamovi

### Success Factors

1.  **Regular Assessment**: Integrate quality checks throughout data
    lifecycle
2.  **Visual Interpretation**: Leverage visual patterns for deeper
    insights
3.  **Threshold Customization**: Adjust quality standards for research
    context
4.  **Documentation Standards**: Maintain comprehensive quality audit
    trails
5.  **Continuous Monitoring**: Implement ongoing quality surveillance

Check the source and collection process before acting on a rejected MCAR
test, duplicate row or flagged outlier. The analysis leaves the original
data unchanged.

------------------------------------------------------------------------

*This guide covers the options and outputs of the `dataquality` analysis
in ClinicoPathDescriptives with worked examples for clinical research
data.*
