# Clinical Research Workflow with ClinicoPathDescriptives

## What can we learn from these records?

Use the R dataset `histopathology` to describe the two recorded groups.
The 250 records include 129 labeled Treatment, 120 labeled Control and
one without a group. Another record in the Control group lacks outcome
status. Account for both exclusions when comparing the groups.

This teaching dataset has several fields that could be mistaken for
distinct endpoints. In the R file, `Outcome`, `Death` and `Mortality5yr`
encode the same observed status. The largest recorded `OverallTime` is
58.2. Even if these durations are months, the file cannot establish
five-year follow-up. Report the recorded status once. For survival
estimation, establish the time origin, units, event and censoring rules
before using a time-to-event method.

The R examples below use the labels from the bundled R data. Check
coding again after import into jamovi. The [saved
examples](https://www.serdarbalci.com/ClinicoPathDescriptives/articles/00-guided-examples.md)
use the variable names displayed in the workbook. Run the chunks in
order or set `eval = TRUE` in the setup chunk to render them all.

``` r

library(ClinicoPathDescriptives)
library(dplyr)
library(knitr)

# Load the dataset
data("histopathology", package = "ClinicoPathDescriptives")
with(histopathology, table(Group, Outcome, useNA = "ifany"))
with(histopathology, table(Death, Outcome, useNA = "ifany"))
with(histopathology, table(Mortality5yr, Outcome, useNA = "ifany"))

# Clean and prepare data for analysis
clinical_data <- histopathology %>%
  mutate(
    Outcome_Status = factor(Outcome, levels = c(0, 1),
                            labels = c("No recorded event", "Recorded event")),
    Grade = factor(Grade),
    TStage = factor(TStage),
    # Create age groups
    Age_Group = case_when(
      Age < 40 ~ "< 40 years",
      Age >= 40 & Age < 60 ~ "40-59 years",
      Age >= 60 ~ ">= 60 years"
    ),
    # Combine invasion markers
    Invasion_Profile = case_when(
      LVI == "Present" & PNI == "Present" ~ "Both LVI+PNI",
      LVI == "Present" & PNI == "Absent" ~ "LVI Only",
      LVI == "Absent" & PNI == "Present" ~ "PNI Only",
      LVI == "Absent" & PNI == "Absent" ~ "Neither",
      TRUE ~ NA_character_
    )
  )

# Quick overview
table(clinical_data$Invasion_Profile, useNA = "ifany")
stopifnot(sum(is.na(clinical_data$Invasion_Profile)) == 2L)
```

Only two explicitly absent markers qualify as “Neither”. Here, 96
records meet that definition, 37 have both markers present and two lack
one result. Missing marker values stay missing. `Grade` and
`Grade_Level` also have different values in this dataset. Use the same
field when reproducing an analysis.

## Phase 1: Initial Data Exploration

### Dataset Overview and Quality Check

The `vartree` function draws a tree of counts for a sequence of
categorical variables: each level of the first variable is split by the
second, and so on. Keep the list short, because every added variable
multiplies the number of nodes.

The R wrapper requires the five level arguments `percvarLevel`,
`pruneLevel1`, `pruneLevel2`, `followLevel1` and `followLevel2`. Pass
`NULL` for each unused level. The corresponding variables `percvar`,
`summaryvar`, `prunebelow` and `follow` already default to `NULL`.

``` r

tree <- vartree(
  data = clinical_data,
  vars = c("Group", "Sex", "Age_Group"),
  percvar = NULL,
  percvarLevel = NULL,
  summaryvar = NULL,
  prunebelow = NULL,
  pruneLevel1 = NULL,
  pruneLevel2 = NULL,
  follow = NULL,
  followLevel1 = NULL,
  followLevel2 = NULL
)

# In jamovi the tree is drawn in the results panel. In R it is returned as
# HTML (an embedded SVG) in tree$text1$content.
```

### Demographic and Clinical Characteristics

``` r

# Comprehensive Table One - Baseline Characteristics
cat("Table 1: Baseline Patient Characteristics\n")
cat("==========================================\n\n")

baseline_table <- tableone(
  data = clinical_data,
  vars = c("Age", "Sex", "Race", "Age_Group", "Grade", "TStage",
           "PreinvasiveComponent", "LVI", "PNI", "LymphNodeMetastasis",
           "MeasurementA", "MeasurementB")
)

print(baseline_table)
```

### Age and Sex Distribution

``` r

# Age and sex distribution of the cohort.
# `female` and `male` are Level options; the jamovi compiler forbids defaults on
# Level, so both are REQUIRED arguments of the R wrapper.
# `agepyramid` has no grouping option - subset the data for a per-group pyramid.
agepyramid(
  data = clinical_data,
  age = "Age",
  gender = "Sex",
  female = "Female",
  male = "Male"
)
```

## Phase 2: Pathological Analysis

### Tumor Characteristics by Treatment Group

``` r

# Cross-tabulation of pathological features
crosstable(
  data = clinical_data,
  vars = c("Grade", "TStage", "LymphNodeMetastasis"),
  group = "Group"
)
```

### Invasion Pattern Analysis

``` r

# Analyze invasion patterns
crosstable(
  data = clinical_data,
  vars = c("LVI", "PNI"),
  group = "Group"
)
```

### Co-occurrence of pathological features

The order of axes is a display choice. The ribbons connect findings on
the same record. They cannot establish the sequence in which disease
developed.

``` r

# Joint counts of pathological findings
alluvial(
  data = clinical_data,
  vars = c("Grade", "TStage", "LVI", "LymphNodeMetastasis"),
  condensationvar = "Group"
)
```

## Phase 3: Biomarker Analysis

### Biomarker Distribution

``` r

# Summarize continuous biomarkers.
# `summarydata` accepts only continuous `vars`. It has no grouping option, so
# stratified summaries are obtained by subsetting the data before the call.
biomarker_summary <- summarydata(
  data = clinical_data,
  vars = c("MeasurementA", "MeasurementB", "OverallTime"),
  distr = TRUE,
  outliers = TRUE,
  decimal_places = 2
)

print(biomarker_summary)
```

### Biomarker Distribution Within a Tumor Grade

``` r

# Biomarker analysis for grade 3 tumors
summarydata(
  data = dplyr::filter(clinical_data, Grade == "3"),
  vars = c("MeasurementA", "MeasurementB"),
  report_sentences = TRUE
)
```

## Phase 4: Outcome Analysis

### Recorded status by group

``` r

outcome_analysis <- crosstable(
  data = clinical_data,
  vars = "Outcome_Status",
  group = "Group",
  sty = "nejm",
  excl = TRUE
)
print(outcome_analysis)
```

The event proportion uses only records with both group and status
available. The denominators are 119 in Control and 129 in Treatment.
Phase 7 checks the counts directly and reports the number of unknown
outcomes by group.

### Outcome by Pathological Factors

``` r

# Analyze outcomes by key pathological factors.
# `p_adjust` controls multiple-testing correction:
# none (default), bonferroni, holm, BH or BY. It applies to the gtsummary
# style only, which is the default `sty`.
crosstable(
  data = clinical_data,
  vars = c("Grade", "TStage", "LymphNodeMetastasis"),
  group = "Outcome_Status",
  p_adjust = "holm"
)
```

## Phase 5: Relationships Between Factors and Outcome

### Flow Between Group, Grade and Nodal Status

``` r

# Alluvial diagram of group, grade and nodal status
alluvial(
  data = clinical_data,
  vars = c("Group", "Grade", "LymphNodeMetastasis"),
  condensationvar = "Outcome_Status"
)
```

### Biomarker Level and Outcome

``` r

# Create high/low biomarker groups at the median. This is for illustration:
# dichotomizing a continuous marker discards information.
clinical_data_biomarker <- clinical_data %>%
  mutate(
    MeasurementA_Level = ifelse(MeasurementA > median(MeasurementA, na.rm = TRUE),
                               "High", "Low"),
    MeasurementB_Level = ifelse(MeasurementB > median(MeasurementB, na.rm = TRUE),
                               "High", "Low")
  )

# Analyze biomarker levels vs outcomes
crosstable(
  data = clinical_data_biomarker,
  vars = c("MeasurementA_Level", "MeasurementB_Level"),
  group = "Outcome_Status"
)
```

### Overlap of Invasion Markers and Outcome

``` r

# Venn diagram of invasion markers and outcome.
# Preserve the original character labels and missing values for each marker.
# Supply the positive category for each selected variable and NULL for unused levels.
clinical_venn <- clinical_data %>%
  mutate(
    Recorded_event = factor(ifelse(Outcome_Status == "Recorded event", "Yes", "No"))
  )

venn(
  data = clinical_venn,
  var1 = "LVI",
  var1true = "Present",
  var2 = "PNI",
  var2true = "Present",
  var3 = "LymphNodeMetastasis",
  var3true = "Present",
  var4 = "Recorded_event",
  var4true = "Yes",
  var5 = NULL,
  var5true = NULL,
  var6 = NULL,
  var6true = NULL,
  var7 = NULL,
  var7true = NULL
)
```

## Phase 6: Data Quality Assessment

### Missingness, Duplicates and Outliers

``` r

# Multi-variable quality overview
dataquality(
  data = clinical_data,
  vars = c("Age", "OverallTime", "MeasurementA", "MeasurementB", "Sex", "LVI"),
  check_missing = TRUE,
  check_duplicates = TRUE
)

# Closer look at one variable
checkdata(
  data = clinical_data,
  var = "OverallTime"
)
```

[`benford()`](https://www.serdarbalci.com/ClinicoPathDescriptives/reference/benford.md)
is not used here: a leading-digit comparison needs a positive variable
that spans at least two orders of magnitude, and none of the study
variables does (`MeasurementA` has negative values; `OverallTime` runs
from 2.9 to 58.2).

### Distribution of Rater Scores

Note: ClinicoPathDescriptives does not compute inter-rater agreement
statistics; these are provided by the **meddecide** module.
[`reportcat()`](https://www.serdarbalci.com/ClinicoPathDescriptives/reference/reportcat.md)
below reports the frequency distribution of each rater’s categorical
scores only.

``` r

# Frequency summary of each rater's scores
rater_data <- clinical_data %>%
  select(starts_with("Rater")) %>%
  select_if(~!all(is.na(.)))

if(ncol(rater_data) > 0) {
  reportcat(
    data = clinical_data,
    vars = names(rater_data)[1:min(3, ncol(rater_data))]
  )
}
```

## Phase 7: Summary and Conclusions

### Outcome Summary by Treatment Group

``` r

# Count the row with unknown group separately.
sum(is.na(clinical_data$Group))
treatment_summary <- clinical_data %>%
  filter(!is.na(Group)) %>%
  group_by(Group) %>%
  summarise(
    records = n(),
    known = sum(!is.na(Outcome_Status)),
    unknown = records - known,
    events = sum(Outcome_Status == "Recorded event", na.rm = TRUE),
    percent = if (known > 0) round(100 * events / known, 1) else NA_real_,
    .groups = "drop"
  )

kable(treatment_summary, caption = "Recorded events by group",
      col.names = c("Group", "Records", "Known", "Unknown", "Events", "Events (%)"))
```

In Control, 82 of 119 records with known status had a recorded event
(68.9%). In Treatment, 87 of 129 did (67.4%). These proportions use the
recorded status at observation. They do not account for censoring,
differences in time at risk or differences in baseline characteristics.

### Drafting the Findings

The findings paragraph of a report is written from the outputs above:

1.  **Baseline Characteristics**: Table One for the cohort, and the
    cross tables by `Group` for between-group differences (add
    `showSMD = TRUE` for standardized mean differences when balance
    matters).

2.  **Primary Outcome**: Recorded event proportions by group, including
    the numerator, known-status denominator and count of unknown
    outcomes.

3.  **Pathological Factors**: The cross table of grade, T stage and
    nodal status by outcome, with Holm-adjusted p-values.

4.  **Biomarkers**: The distribution summaries of Measurement A and B,
    overall and within grade.

5.  **Data Quality**: Missingness, duplicates and outliers from the
    quality checks.

These are unadjusted, descriptive comparisons. They do not establish
treatment efficacy, and they do not replace time-to-event or
multivariable analysis.

## Outputs of This Workflow

- **Table 1**: Baseline characteristics
- **Figures**: Age pyramid, alluvial diagrams, Venn diagram
- **Supplementary Tables**: Cross-tabulations and biomarker summaries

## Reproducibility Notes

When adapting the examples to another dataset, first review the
following steps.

1.  Adjusting variable names in the analysis functions
2.  Modifying grouping variables as needed
3.  Adding additional statistical tests for specific research questions
4.  Customizing visualizations for publication requirements

## Conclusion

This vignette has demonstrated a complete clinical research workflow
using ClinicoPathDescriptives, from data preparation and exploration to
descriptive comparison and reporting.

## Next Steps

For more specialized analyses and detailed documentation, please refer
to the [guided
examples](https://www.serdarbalci.com/ClinicoPathDescriptives/articles/00-guided-examples.md).
