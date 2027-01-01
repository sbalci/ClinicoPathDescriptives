# ClinicoPath Descriptives 01: Introduction to Descriptive Statistics for Pathologists

## Introduction

Begin with a question about the data. For a description of the whole
cohort, choose Table One. For a comparison across groups, choose Cross
Tables. For a particular cell in a contingency table, inspect the
observed and expected counts in Chi-Square Post-Hoc Tests. All three are
saved in **Histopathology Data Including Analysis** in the jamovi Data
Library. The [workbook
exercises](https://www.serdarbalci.com/ClinicoPathDescriptives/articles/00-guided-examples.md)
show why their sample sizes differ.

### What is ClinicoPathDescriptives?

ClinicoPathDescriptives is a jamovi module and R package from the
ClinicoPath family that focuses on:

- **Clinical Data Summarization**: Generate Table One summaries,
  cross-tabulations, and descriptive statistics tailored for medical
  research
- **Quality Assessment**: Data quality checks, missing data analysis,
  outlier detection, and Benford’s law screening
- **Visual Exploration**: Age pyramids, alluvial diagrams, Venn
  diagrams, and variable trees
- **Reporting Aids**: Plain-language summaries, copy-ready report
  sentences, and journal-style table layouts

> **Scope note.** Agreement / inter-rater reliability analyses are
> **not** part of ClinicoPathDescriptives - they are provided by the
> **meddecide** module. This module ships exactly fourteen analyses:
> `agepyramid`, `alluvial`, `benford`, `categorize`, `checkdata`,
> `chisqposttest`, `crosstable`, `dataquality`, `outlierdetection`,
> `reportcat`, `summarydata`, `tableone`, `vartree`, `venn`.

### Key Features

#### 1. Table One Generation

[`tableone()`](https://www.serdarbalci.com/ClinicoPathDescriptives/reference/tableone.md)
takes a single `vars` list. There is no `explanatory`/`dependent`
split - use
[`crosstable()`](https://www.serdarbalci.com/ClinicoPathDescriptives/reference/crosstable.md)
when you need a grouping (column) variable.

``` r

# Generate comprehensive Table One
library(ClinicoPathDescriptives)
data(histopathology)

# Basic Table One
tableone(
  data = histopathology,
  vars = c("Grade_Level", "Age", "MeasurementA"),
  sty = "t1",   # t1 Standard medical format | t2 Publication-ready descriptives |
                # t3 Comprehensive descriptive table | t4 Simple frequency tables
  excl = FALSE
)
```

#### 2. Advanced Cross-tabulations

[`crosstable()`](https://www.serdarbalci.com/ClinicoPathDescriptives/reference/crosstable.md)
uses `vars` (the row variables) and `group` (the column variable).

``` r

# Enhanced cross-tabulation with medical formatting
crosstable(
  data = histopathology,
  vars = c("Grade_Level", "LVI"),
  group = "Group",  # must be a factor - `Outcome` is stored as numeric 0/1
  sty = "gtsummary", # arsenal | finalfit | gtsummary | nejm | lancet | hmisc
  pcat = "chisq"    # chisq | fisher
)
```

#### 3. Data Quality Assessment

``` r

# Comprehensive data quality check
dataquality(
  data = histopathology,
  vars = c("Age", "Grade", "TStage", "MeasurementA"),
  check_missing = TRUE,
  check_duplicates = TRUE,
  missing_threshold_visual = 10,  # percent, not a proportion
  plot_missing_patterns = TRUE,
  showSummary = TRUE,
  showRecommendations = TRUE
)
```

### Clinical Applications

#### Pathology Research

- Cohort and specimen characteristics tables
- Biomarker distributions and marker overlap (Venn / UpSet)
- Category flow between stages or time points (alluvial diagrams)
- Data-quality screening before analysis

#### Clinical Trials

- Baseline characteristics tables
- Enrollment summaries
- Safety reporting
- Efficacy endpoints description

#### Epidemiological Studies

- Population characteristics
- Risk factor analysis
- Screening program evaluation
- Public health surveillance

### Integration with Clinical Workflows

ClinicoPathDescriptives has no direct connection to clinical systems. It
works on tabular data opened in jamovi or R, for example exports from:

1.  **Laboratory Information Systems (LIS)**
2.  **Electronic Health Records (EHR)**
3.  **Research Electronic Data Capture (REDCap)**
4.  **Clinical Data Management Systems**

### Available Functions

These are the fourteen analyses shipped by ClinicoPathDescriptives.

#### Core Descriptive Functions

- [`tableone()`](https://www.serdarbalci.com/ClinicoPathDescriptives/reference/tableone.md):
  Comprehensive Table One generation (`sty`: t1/t2/t3/t4)
- [`crosstable()`](https://www.serdarbalci.com/ClinicoPathDescriptives/reference/crosstable.md):
  Cross-tabulation with statistical tests (`vars` x `group`)
- [`summarydata()`](https://www.serdarbalci.com/ClinicoPathDescriptives/reference/summarydata.md):
  Descriptive statistics for continuous variables
- [`reportcat()`](https://www.serdarbalci.com/ClinicoPathDescriptives/reference/reportcat.md):
  Counts and percentages for categorical variables
- [`chisqposttest()`](https://www.serdarbalci.com/ClinicoPathDescriptives/reference/chisqposttest.md):
  Chi-square post-hoc pairwise comparisons

#### Data Quality and Preparation Functions

- [`dataquality()`](https://www.serdarbalci.com/ClinicoPathDescriptives/reference/dataquality.md):
  Multi-variable visual quality assessment
- [`checkdata()`](https://www.serdarbalci.com/ClinicoPathDescriptives/reference/checkdata.md):
  Single-variable quality check (completeness, outliers, patterns)
- [`outlierdetection()`](https://www.serdarbalci.com/ClinicoPathDescriptives/reference/outlierdetection.md):
  Univariate / multivariate / composite outlier identification
- [`benford()`](https://www.serdarbalci.com/ClinicoPathDescriptives/reference/benford.md):
  Leading-digit (Benford’s law) screening of positive numeric data; a
  departure is a prompt to look closer, never evidence of fraud
- [`categorize()`](https://www.serdarbalci.com/ClinicoPathDescriptives/reference/categorize.md):
  Convert a continuous variable into categories

#### Visualization and Exploration

- [`agepyramid()`](https://www.serdarbalci.com/ClinicoPathDescriptives/reference/agepyramid.md):
  Age-sex pyramid
- [`alluvial()`](https://www.serdarbalci.com/ClinicoPathDescriptives/reference/alluvial.md):
  Alluvial diagrams
- [`venn()`](https://www.serdarbalci.com/ClinicoPathDescriptives/reference/venn.md):
  Venn and UpSet diagrams (up to 7 sets)
- [`vartree()`](https://www.serdarbalci.com/ClinicoPathDescriptives/reference/vartree.md):
  Hierarchical variable tree

#### Analyses provided by other modules

- Agreement / inter-rater reliability - **meddecide** module
- Waterfall and swimmer plots - **OncoPath** module

### Getting Started

#### Installation and Setup

``` r

# In jamovi: Modules > jamovi library > ClinicoPathDescriptives
# For R users (development version):
# remotes::install_github("sbalci/ClinicoPathDescriptives")

library(ClinicoPathDescriptives)
```

#### Basic Workflow

``` r

# 1. Load your clinical data
data(histopathology)

# 2. Check data quality (`vars` is required)
quality_check <- dataquality(
  data = histopathology,
  vars = c("Age", "Grade", "MeasurementA"),
  check_missing = TRUE
)

# 3. Generate descriptive statistics
table_one <- tableone(
  data = histopathology,
  vars = c("Age", "Grade", "MeasurementA")
)

# 4. Create cross-tabulations
cross_tab <- crosstable(
  data = histopathology,
  vars = "Grade_Level",
  group = "Group"
)

# 5. Print a result object to see its tables
cross_tab
```

### Best Practices

#### 1. Data Preparation

- Ensure consistent variable naming
- Use appropriate data types (factors for categorical variables)
- Handle missing data appropriately
- Validate data entry errors

#### 2. Variable Selection

- Include clinically relevant variables
- Consider regulatory requirements
- Balance comprehensiveness with clarity
- Group related variables logically

#### 3. Statistical Considerations

- Choose appropriate tests for data types
- Consider multiple testing corrections
- Report confidence intervals
- Include effect sizes when relevant

#### 4. Reporting Standards

- Follow CONSORT guidelines for trials
- Adhere to STROBE guidelines for observational studies
- Use standard medical terminology
- Include appropriate disclaimers

### Related Vignettes

For more specific applications, see:

- [Data Quality and
  Exploration](https://www.serdarbalci.com/ClinicoPathDescriptives/articles/04-data-quality-exploration.md)
- [Comprehensive Data Quality
  Guide](https://www.serdarbalci.com/ClinicoPathDescriptives/articles/01-comprehensive-data-quality.md)
- [Clinical
  Workflow](https://www.serdarbalci.com/ClinicoPathDescriptives/articles/clinical-workflow.md)

### Support and Resources

#### Documentation

- Function reference:
  [`?tableone`](https://www.serdarbalci.com/ClinicoPathDescriptives/reference/tableone.md),
  [`?crosstable`](https://www.serdarbalci.com/ClinicoPathDescriptives/reference/crosstable.md),
  etc.
- Package documentation:
  [`help(package = "ClinicoPathDescriptives")`](https://www.serdarbalci.com/ClinicoPathJamoviModule/reference)
- Online documentation: [ClinicoPathDescriptives
  Website](https://www.serdarbalci.com/ClinicoPathDescriptives/)

#### Community

- [GitHub
  Issues](https://github.com/sbalci/ClinicoPathJamoviModule/issues):
  Report bugs and request features

#### Citation

When using ClinicoPathDescriptives in your research, please cite:

    Balci S (2026). ClinicoPathDescriptives: Descriptive Analysis for
    Clinicopathological Research. R package version 1.2.3.
    https://www.serdarbalci.com/ClinicoPathDescriptives/ doi:10.5281/zenodo.3997188

### Reporting

Give the number of records contributing to each result. Explain missing
values and exclusions, the test actually run, and any adjustment for
multiple comparisons. Review the generated prose against the table
before quoting it.
