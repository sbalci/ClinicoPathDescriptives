# ClinicoPathDescriptives

[![R-CMD-check](https://github.com/sbalci/ClinicoPathDescriptives/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/sbalci/ClinicoPathDescriptives/actions/workflows/R-CMD-check.yaml)
[![docs-pkgdown](https://img.shields.io/badge/docs-pkgdown-blue.svg)](https://www.serdarbalci.com/ClinicoPathDescriptives/)
[![License: GPL (>= 2)](https://img.shields.io/badge/License-GPL%20(%3E%3D%202)-blue.svg)](https://www.gnu.org/licenses/old-licenses/gpl-2.0.en.html)
[![jamovi](https://img.shields.io/badge/jamovi-module-blue)](https://www.jamovi.org)

## Overview

**ClinicoPathDescriptives** is an R package and jamovi module designed specifically for descriptive analysis, data profiling, and population visualization in clinicopathological research. As the descriptive analytics engine of the **ClinicoPath** ecosystem, it bridges statistical methodology and clinical research workflows through both programmatic R functions and an intuitive graphical interface in jamovi (under the **Exploration** menu).

The package emphasizes reproducible research workflows, publication-ready baseline tables, interactive data validation, and natural language interpretation of results—making descriptive statistics accessible to clinicians, pathologists, and researchers.

---

## Analysis Suite (14 Analyses)

ClinicoPathDescriptives provides **14 distinct analyses** organized into five functional groups:

| Category | Analysis | Function | Key Clinical Features |
| :--- | :--- | :--- | :--- |
| **Descriptive Tables** | **Table One** | `tableone` | Overall-cohort baseline characteristics, counts, continuous summaries, and missing values in four output styles (`t1`–`t4`). |
| **Descriptive Tables** | **Continuous Summaries** | `summarydata` | Descriptive statistics for continuous variables with Type-1 distribution diagnostics, scale-safe 1.5 x IQR outlier screening, and draft statistical summary sentences. |
| **Descriptive Tables** | **Categorical Summaries** | `reportcat` | Unweighted and weighted frequency and percentage distributions for categorical variables with clinical context and formatted summary text. |
| **Comparisons** | **Cross Tables** | `crosstable` | Compare categorical and continuous variables across groups in six styles with hypothesis tests, optional multiple-testing correction, unweighted two-group SMDs, and data-quality warnings. |
| **Comparisons** | **Chi-Square Post-Hoc Tests** | `chisqposttest` | Overall chi-square or Fisher's exact test, adjusted standardized residuals, and omnibus-gated pairwise comparisons with Bonferroni, Holm, or FDR adjustments and bootstrap Cramér's V intervals. |
| **Visualizations** | **Age Pyramid** | `agepyramid` | Demographic and cohort population pyramid plots with flexible age binning or presets, unweighted or weighted counts/percentages, split by sex or subgroup. |
| **Visualizations** | **Alluvial Diagrams** | `alluvial` | Categorical flow diagrams visualizing patient journeys, disease staging transitions, and multi-line therapy trajectories with GG Alluvial and Easy Alluvial engines. |
| **Visualizations** | **Variable Tree** | `vartree` | Hierarchical data structure trees summarizing counts, percentages, optional continuous variable summaries, and ordered pattern/sequence tables with subgroup pruning. |
| **Visualizations** | **Venn Diagram** | `venn` | Explore overlap between two to seven categorical sets with classic and advanced Venn diagrams, UpSetR and ComplexUpset plots, intersection tables, and saved membership columns. |
| **Data Quality** | **Multi-Variable Visual Quality** | `dataquality` | Multi-variable data health dashboard summarizing missingness patterns, Little's MCAR test, duplicates, constant variables, outliers, and visual quality overviews. |
| **Data Quality** | **Single Variable Quality Check** | `checkdata` | Screens a single variable for completeness, missingness patterns, consensus outliers, distribution shape, duplicates, and optional clinical plausibility checks with a transparent heuristic grade. |
| **Data Quality** | **Outlier Detection** | `outlierdetection` | Screen continuous variables with univariate (Z-score, robust Z-score/MAD, IQR, ETI, HDI), multivariate (classical and robust OGK Mahalanobis, MCD, ICS, OPTICS, LOF), and composite voting methods with row-aligned flags/scores. |
| **Data Quality** | **Benford Analysis** | `benford` | Compare the first one, two, or three digits of suitable positive values with Benford frequencies using chi-square, Mantissa Arc Test, and Nigrini's MAD. Departures alone cannot establish fraud. |
| **Data Preparation** | **Categorize Continuous Variables** | `categorize` | Bin continuous variables into ordered categories using equal-width intervals, quantiles (type 7), manual breaks, mean ± SD bands, median split, or Fisher-Jenks natural breaks, with optional output column. |

---

## Installation

### In jamovi (Recommended)

1. Open **jamovi** (>= 2.7.27).
2. Click the **Modules** button (**+**) in the top right corner.
3. Select **jamovi library**.
4. Search for **ClinicoPathDescriptives** (analyses appear under **Exploration**).
5. Click **Install**.

### As an R Package

```r
# Install development version from GitHub
remotes::install_github("sbalci/ClinicoPathDescriptives")
```

---

## Quick Start (R Interface)

```r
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

# 2. Cross-tabulation of categorical variable LVI by Sex with chi-square test
crosstable_result <- ClinicoPathDescriptives::crosstable(
  data = histopathology,
  vars = "LVI",
  group = "Sex",
  pcat = "chisq"
)

# 3. Alluvial diagram of Sex and histological Grade_Level
alluvial_plot <- ClinicoPathDescriptives::alluvial(
  data = histopathology,
  vars = c("Sex", "Grade_Level"),
  showFlowTable = TRUE
)

# 4. Demographic age pyramid
pyramid_plot <- ClinicoPathDescriptives::agepyramid(
  data = histopathology,
  age = "Age",
  gender = "Sex",
  female = "Female",
  male = "Male"
)
```

---

### Saved examples in jamovi

In the Data Library, open **Histopathology Data Including Analysis** to compare groups, view the age pyramid by sex, and inspect overlap between LVI and PNI. **Treatment Response** summarizes response values and checks their distribution and possible outliers. **Benford Analysis** provides separate positive-valued examples. Additional saved examples are included for **Table One**, **Age Pyramid**, **Single Variable Quality Check**, **Multi-Variable Visual Quality**, **Summary of Categorical Variables**, and **Summary of Continuous Variables**.

## Documentation & Resources

- **Module Website & Vignettes**: [https://www.serdarbalci.com/ClinicoPathDescriptives/](https://www.serdarbalci.com/ClinicoPathDescriptives/)
- **ClinicoPath Umbrella Ecosystem**: [https://www.serdarbalci.com/ClinicoPathJamoviModule/](https://www.serdarbalci.com/ClinicoPathJamoviModule/)
- **GitHub Repository**: [https://github.com/sbalci/ClinicoPathDescriptives/](https://github.com/sbalci/ClinicoPathDescriptives/)
- **Issue Tracker & Feature Requests**: [GitHub Issues](https://github.com/sbalci/ClinicoPathJamoviModule/issues)

---

## Citation

If you use ClinicoPathDescriptives in your research or publications, please cite:

```bibtex
@manual{balci2026clinicopathdescriptives,
  title  = {ClinicoPathDescriptives: Descriptive Analysis for Clinicopathological Research},
  author = {Serdar Balci},
  year   = {2026},
  url    = {https://www.serdarbalci.com/ClinicoPathDescriptives/},
  doi    = {10.5281/zenodo.3997188}
}
```

## License

GPL (>= 2) — see the [LICENSE.md](LICENSE.md) file for details.
