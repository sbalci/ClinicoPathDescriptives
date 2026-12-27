# ClinicoPathDescriptives

[![R-CMD-check](https://github.com/sbalci/ClinicoPathDescriptives/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/sbalci/ClinicoPathDescriptives/actions/workflows/R-CMD-check.yaml)
[![docs-pkgdown](https://img.shields.io/badge/docs-pkgdown-blue.svg)](https://www.serdarbalci.com/ClinicoPathDescriptives/)
[![License: GPL (\>=
2)](https://img.shields.io/badge/License-GPL%20(%3E%3D%202)-blue.svg)](https://www.gnu.org/licenses/old-licenses/gpl-2.0.en.html)
[![jamovi](https://img.shields.io/badge/jamovi-module-blue)](https://www.jamovi.org)

ClinicoPathDescriptives provides 14 analyses for describing a cohort,
checking data quality and comparing groups in jamovi or R. In jamovi,
find the analyses under **Exploration**.

## Start with a saved example

Open **☰ → Open → Data Library → ClinicoPathDescriptives**. Double-click
a result to see its settings. Save a copy before experimenting, change
one setting at a time and compare the new denominator with the one in
the introductory note.

| Data Library example | What to try |
|----|----|
| [Histopathology Data Including Analysis](https://github.com/sbalci/ClinicoPathDescriptives/blob/HEAD/data/histopathologyDescriptives.omv) | Compare the Table One and Cross Tables populations. Inspect both summaries, the alluvial diagram, age pyramid, variable tree and Venn diagram. In Chi-Square Post-Hoc Tests, switch Holm to Bonferroni. |
| [Table One](https://github.com/sbalci/ClinicoPathDescriptives/blob/HEAD/data/tableone_test.omv) | Compare four layouts. Turn off complete-case exclusion in the laboratory panel and check which denominators change. |
| [Summary of Categorical Variables](https://github.com/sbalci/ClinicoPathDescriptives/blob/HEAD/data/reportcat_test.omv) | For `biomarker_optional`, explain why 40 high results represent 33.3% of recorded results and 13.3% of all rows. |
| [Summary of Continuous Variables](https://github.com/sbalci/ClinicoPathDescriptives/blob/HEAD/data/summarydata_test.omv) | Compare symmetric and skewed measurements. Change the age binning method in Categorize Continuous Variables. Compare the three votes in Outlier Detection. |
| [Age Pyramid](https://github.com/sbalci/ClinicoPathDescriptives/blob/HEAD/data/agepyramid_test.omv) | Change five-year bands to ten-year bands. Compare the two plots and the counts. |
| [Single Variable Quality Check](https://github.com/sbalci/ClinicoPathDescriptives/blob/HEAD/data/checkdata_test.omv) | Compare site, age and ALT. Change the rare-category threshold for the site variable. |
| [Multi-Variable Visual Quality](https://github.com/sbalci/ClinicoPathDescriptives/blob/HEAD/data/dataquality_test.omv) | Remove the variable with the highest missing fraction and recalculate the complete-case count. |
| [Benford Analysis](https://github.com/sbalci/ClinicoPathDescriptives/blob/HEAD/data/benford_test.omv) | Compare one and two leading digits on the same variable. Check the usable sample size and precision warnings. |
| [Treatment Response](https://github.com/sbalci/ClinicoPathDescriptives/blob/HEAD/data/treatmentResponse.omv) | Compare IQR screening with consensus flags for 238 recorded values. Account for the other 12 rows. |

The [guided workbook
article](https://www.serdarbalci.com/ClinicoPathDescriptives/articles/00-guided-examples.html)
gives worked answers and R checks for the nine files. The [vignette
index](https://www.serdarbalci.com/ClinicoPathDescriptives/articles/index.html)
links to individual analyses.

### Before interpreting a result

- Define the observation unit. Several specimens from one person may be
  dependent. A repeated value alone is insufficient reason to delete a
  record.
- Use one frequency source. If the same dataset weight is selected under
  **Counts** or **Weight Variable**, Chi-Square Post-Hoc Tests and GG
  Alluvial apply it once. Different sources trigger an error. Check the
  total against the source frequencies after exclusions.
- Declare missing values and verify units before screening. Review flags
  against source records. The heuristic quality score and clinical
  plausibility checks cannot establish whether a measurement is
  clinically valid.
- Compare like denominators. A recorded outcome proportion ignores
  follow-up time and censoring. A p-value alone cannot establish
  clinical importance or treatment benefit.

### Three checks before reporting a result

1.  **Which observations contributed?** In Multi-Variable Visual
    Quality, compare all rows, complete cases and the sample used by
    Little’s test. A row with every eligible numeric field missing
    contributes to missingness summaries alone. A partially observed row
    can still inform the test.
2.  **Is the group summary plausible?** In Cross Tables, check a group
    against the source rows. A study arm called *Overall* keeps its own
    statistics. When the selected mean comparison has no within-group
    variation, report the descriptive results and why the F test was
    omitted.
3.  **Does the unit match the column?** Single Variable Quality Check
    applies the same creatinine screen in mg/dL, mg/L, µmol/L and
    mmol/L. A flagged result calls for verification of the units,
    specimen and source record. Clinical interpretation requires the
    appropriate laboratory reference information.

## Analysis Suite (14 Analyses)

ClinicoPathDescriptives provides **14 distinct analyses** organized into
five functional groups:

| Category | Analysis | Function | Key Clinical Features |
|:---|:---|:---|:---|
| **Descriptive Tables** | **Table One** | `tableone` | Overall-cohort baseline characteristics, counts, continuous summaries, and missing values in four output styles (`t1`–`t4`). |
| **Descriptive Tables** | **Continuous Summaries** | `summarydata` | Descriptive statistics for continuous variables with Type-1 distribution diagnostics, 1.5 × IQR outlier screening, and draft statistical summary sentences. |
| **Descriptive Tables** | **Categorical Summaries** | `reportcat` | Unweighted and weighted frequency and percentage distributions for categorical variables with clinical context and formatted summary text. |
| **Comparisons** | **Cross Tables** | `crosstable` | Compare categorical and continuous variables across groups in six styles with hypothesis tests, optional multiple-testing correction, unweighted two-group SMDs, and data-quality warnings. |
| **Comparisons** | **Chi-Square Post-Hoc Tests** | `chisqposttest` | Overall chi-square or Fisher’s exact test, adjusted standardized residuals, and omnibus-gated pairwise comparisons with Bonferroni, Holm, or FDR adjustments and bootstrap Cramér’s V intervals. |
| **Visualizations** | **Age Pyramid** | `agepyramid` | Demographic and cohort population pyramid plots with flexible age binning or presets, unweighted or weighted counts/percentages, split by sex or subgroup. |
| **Visualizations** | **Alluvial Diagrams** | `alluvial` | Show joint frequencies across selected categories. Interpret flows as transitions only when the axes represent successive observations of the same units. |
| **Visualizations** | **Variable Tree** | `vartree` | Hierarchical data structure trees summarizing counts, percentages, optional continuous variable summaries, and ordered pattern/sequence tables with subgroup pruning. |
| **Visualizations** | **Venn Diagram** | `venn` | Explore overlap between two to seven categorical sets with classic and advanced Venn diagrams, UpSetR and ComplexUpset plots, intersection tables, and saved membership columns. |
| **Data Quality** | **Multi-Variable Visual Quality** | `dataquality` | Multi-variable data health dashboard summarizing missingness patterns, Little’s MCAR test, duplicates, constant variables, outliers, and visual quality overviews. |
| **Data Quality** | **Single Variable Quality Check** | `checkdata` | Screens a single variable for completeness, missingness patterns, consensus outliers, distribution shape, duplicates, and optional clinical plausibility checks with a transparent heuristic grade. |
| **Data Quality** | **Outlier Detection** | `outlierdetection` | Screen continuous variables with univariate (Z-score, robust Z-score/MAD, IQR, ETI, HDI), multivariate (classical and robust OGK Mahalanobis, MCD, ICS, OPTICS, LOF), and composite voting methods with row-aligned flags/scores. |
| **Data Quality** | **Benford Analysis** | `benford` | Compare the first one, two, or three digits of suitable positive values with Benford frequencies using chi-square, Mantissa Arc Test, and Nigrini’s MAD. Departures alone cannot establish fraud. |
| **Data Preparation** | **Categorize Continuous Variables** | `categorize` | Bin continuous variables into ordered categories using equal-width intervals, quantiles (type 7), manual breaks, mean ± SD bands, median split, or Fisher-Jenks natural breaks, with optional output column. |

------------------------------------------------------------------------

## Installation

### In jamovi (Recommended)

1.  Open **jamovi** (\>= 2.7.27).
2.  Click the **Modules** button (**+**) in the top right corner.
3.  Select **jamovi library**.
4.  Search for **ClinicoPathDescriptives** (analyses appear under
    **Exploration**).
5.  Click **Install**.

### As an R Package

``` r

# Install development version from GitHub
remotes::install_github("sbalci/ClinicoPathDescriptives")
```

------------------------------------------------------------------------

## Quick Start (R Interface)

``` r

library(ClinicoPathDescriptives)

# Load included clinical histopathology dataset
data("histopathology", package = "ClinicoPathDescriptives")

# 1. Generate an overall-cohort Table One (t1 = Standard medical format)
tableone_result <- ClinicoPathDescriptives::tableone(
  data = histopathology,
  vars = c("Age", "Sex", "Grade_Level"),
  sty = "t1",
  showSummary = TRUE
)

# 2. Check grade by group using individual records and Holm adjustment
grade <- ClinicoPathDescriptives::chisqposttest(
  data = histopathology, rows = "Grade_Level", cols = "Group",
  posthoc = "holm", exp = TRUE, showResiduals = TRUE
)
grade$chisqTable$asDF
grade$posthocTable$asDF

# 3. Cross-tabulation of LVI by Sex
crosstable_result <- ClinicoPathDescriptives::crosstable(
  data = histopathology,
  vars = "LVI",
  group = "Sex",
  pcat = "chisq"
)

# 4. Alluvial diagram of Sex and histological Grade_Level
alluvial_plot <- ClinicoPathDescriptives::alluvial(
  data = histopathology,
  vars = c("Sex", "Grade_Level"),
  showFlowTable = TRUE
)

# 5. Demographic age pyramid
pyramid_plot <- ClinicoPathDescriptives::agepyramid(
  data = histopathology,
  age = "Age",
  gender = "Sex",
  female = "Female",
  male = "Male"
)
```

------------------------------------------------------------------------

## Documentation & Resources

- **Module Website & Vignettes**:
  <https://www.serdarbalci.com/ClinicoPathDescriptives/>
- **ClinicoPath Umbrella Ecosystem**:
  <https://www.serdarbalci.com/ClinicoPathJamoviModule/>
- **GitHub Repository**:
  <https://github.com/sbalci/ClinicoPathDescriptives/>
- **Issue Tracker & Feature Requests**: [GitHub
  Issues](https://github.com/sbalci/ClinicoPathJamoviModule/issues)

------------------------------------------------------------------------

## Citation

If you use ClinicoPathDescriptives in your research or publications,
please cite:

``` bibtex
@manual{balci2026clinicopathdescriptives,
  title  = {ClinicoPathDescriptives: Descriptive Analysis for Clinicopathological Research},
  author = {Serdar Balci},
  year   = {2026},
  url    = {https://www.serdarbalci.com/ClinicoPathDescriptives/},
  doi    = {10.5281/zenodo.3997188}
}
```

## License

GPL (\>= 2) — see the
[LICENSE.md](https://www.serdarbalci.com/ClinicoPathDescriptives/LICENSE.md)
file for details.
