# ClinicoPathDescriptives Vignettes & Guides

**Package Version:** 1.2.0  
**Repository:** <https://github.com/sbalci/ClinicoPathDescriptives>  
**Website:** <https://www.serdarbalci.com/ClinicoPathDescriptives/>

## Getting Started & Workflows

Start in **☰ → Open → Data Library → ClinicoPathDescriptives**. The
[guided workbook article](00-guided-examples.Rmd) maps the nine files to all
14 analyses and shows how to check the numbers. The workbook names in the
[README](../README.md) link to the files themselves.

- [`01-getting-started.Rmd`](01-getting-started.Rmd) — Quick start across the 14 descriptive analyses
- [`01-introduction.Rmd`](01-introduction.Rmd) — Overview of ClinicoPathDescriptives
- [`02-data-quality.Rmd`](02-data-quality.Rmd) — End-to-end data quality workflow
- [`03-data-summary.Rmd`](03-data-summary.Rmd) — Continuous and categorical cohort summaries
- [`04-data-quality-exploration.Rmd`](04-data-quality-exploration.Rmd) — Exploratory quality screening
- [`10-visualization-gallery.Rmd`](10-visualization-gallery.Rmd) — Gallery of descriptive plots
- [`16-use-clinicopath-in-r.Rmd`](16-use-clinicopath-in-r.Rmd) — Using jamovi analyses programmatically in R
- [`clinical-workflow.Rmd`](clinical-workflow.Rmd) — Clinicopathological research workflow
- [`clinical_interpretation_guide.md`](clinical_interpretation_guide.md) — Interpreting descriptive outputs clinically
- [`statistical_methods_reference.md`](statistical_methods_reference.md) — Statistical methods reference

## Per-Analysis Guides (All 14 Shipped Analyses)

| Functional Group | Function | Vignette | Reference Note |
| :--- | :--- | :--- | :--- |
| Descriptive Tables | `tableone` | [`02-tableone.Rmd`](02-tableone.Rmd) | [`tableone_documentation.md`](tableone_documentation.md) |
| Descriptive Tables | `reportcat` | [`03-reportcat.Rmd`](03-reportcat.Rmd) | [`reportcat_documentation.md`](reportcat_documentation.md) |
| Descriptive Tables | `summarydata` | [`03-summarydata.Rmd`](03-summarydata.Rmd) | [`summarydata_documentation.md`](summarydata_documentation.md) |
| Comparisons | `crosstable` | [`09-crosstable.Rmd`](09-crosstable.Rmd) | [`crosstable_documentation.md`](crosstable_documentation.md) |
| Comparisons | `chisqposttest` | [`12-chisqposttest.Rmd`](12-chisqposttest.Rmd) | [`chisqposttest_documentation.md`](chisqposttest_documentation.md) |
| Visualizations | `alluvial` | [`05-alluvial.Rmd`](05-alluvial.Rmd) | [`alluvial_documentation.md`](alluvial_documentation.md) |
| Visualizations | `agepyramid` | [`06-agepyramid.Rmd`](06-agepyramid.Rmd) | [`agepyramid_documentation.md`](agepyramid_documentation.md) |
| Visualizations | `vartree` | [`13-vartree.Rmd`](13-vartree.Rmd) | [`vartree_documentation.md`](vartree_documentation.md) |
| Visualizations | `venn` | [`15-function-venn.Rmd`](15-function-venn.Rmd) | [`venn_documentation.md`](venn_documentation.md) |
| Data Quality | `checkdata` | [`01-comprehensive-data-quality.Rmd`](01-comprehensive-data-quality.Rmd) | [`checkdata_documentation.md`](checkdata_documentation.md) / [`clinicopath-descriptives-checkdata-guide.md`](clinicopath-descriptives-checkdata-guide.md) |
| Data Quality | `benford` | [`04-benford-comprehensive.Rmd`](04-benford-comprehensive.Rmd) | [`benford_documentation.md`](benford_documentation.md) |
| Data Quality | `dataquality` | [`05-dataquality-comprehensive.Rmd`](05-dataquality-comprehensive.Rmd) | [`dataquality_documentation.md`](dataquality_documentation.md) |
| Data Quality | `outlierdetection` | [`11-outlierdetection.Rmd`](11-outlierdetection.Rmd) | [`outlierdetection_documentation.md`](outlierdetection_documentation.md) |
| Data Preparation | `categorize` | [`24-categorize.Rmd`](24-categorize.Rmd) | — |

## Quick Examples

```r
library(ClinicoPathDescriptives)
data("histopathology", package = "ClinicoPathDescriptives")

# Table One (t1 = Standard medical format)
tableone(data = histopathology, vars = c("Age", "Sex", "Grade_Level"), sty = "t1")

# Cross-tabulation
crosstable(data = histopathology, vars = "LVI", group = "Sex", pcat = "chisq")

# Chi-square post-hoc
chisqposttest(data = histopathology, rows = "Grade_Level", cols = "Sex")

# Age pyramid (female and male are required Level arguments)
agepyramid(data = histopathology, age = "Age", gender = "Sex", female = "Female", male = "Male")

# Venn diagram (pass NULL for unused varNtrue Level arguments)
venn(
  data = histopathology,
  var1 = "LVI", var1true = "Present",
  var2 = "PNI", var2true = "Present",
  var3 = NULL, var3true = NULL,
  var4 = NULL, var4true = NULL,
  var5 = NULL, var5true = NULL,
  var6 = NULL, var6true = NULL,
  var7 = NULL, var7true = NULL
)
```
