# Statistical Methods Reference Guide for ClinicoPathDescriptives

Use this guide to choose a comparison and interpret its assumptions. The
[implementation section](#implementation-in-clinicopathdescriptives) identifies
which methods the module runs. The remaining methods provide context for
designs that require other analyses. All numerical examples are for teaching.

## Test Selection Overview

### Decision Framework

1. **Identify the unit of analysis.** Determine whether observations are independent, paired, clustered or repeated. Multiple cores per patient can require a clustered analysis.
2. **Specify the target.** A difference in means, a difference in distributions and an association between categories answer distinct questions.
3. **Check the data.** Review missingness, group sizes, units, spread, ties, censoring and extreme observations. A normality test alone cannot choose the appropriate analysis.

### Quick Reference Table

| Situation | Comparison of means | Comparison using ranks |
|---|---|---|
| Two independent groups | Two-sample t-test | Mann–Whitney U (Wilcoxon rank-sum) |
| Two paired observations per subject | Paired t-test | Wilcoxon signed-rank |
| Three or more independent groups | One-way ANOVA | Kruskal–Wallis |
| Three or more complete repeated observations per subject | Repeated measures ANOVA | Friedman |

For **categorical outcomes** in independent groups, consider Pearson's chi-square or Fisher's exact test. For paired binary outcomes, choose a paired analysis such as McNemar's test. Time-to-event endpoints with censoring need survival methods.

---

## Tests for Continuous Outcomes

### Independent Samples T-Test

#### Purpose and Applications

The two-sample t-test compares means in two independent groups. Matched case-control samples require a paired analysis.

##### Clinical examples

- Comparing mean systolic blood pressure between treatment and control groups
- Comparing mean tumor size between patients with and without a specific mutation
- Comparing mean hospital length of stay between two surgical techniques

#### When to Use

Compare one quantitative measurement across two independent groups. Specify the subtraction order and report sample sizes, means, SDs and the difference in the original units.

#### Assumptions

- Observations are independent within and between groups.
- For small samples, consider how well a normal model fits the measurements within each group. Inspect distributions and influential records. No fixed group size guarantees an adequate approximation.
- The pooled t-test assumes equal group variances. [Welch's t-test](https://stat.ethz.ch/R-manual/R-devel/library/stats/html/t.test.html) allows unequal variances and adjusts the degrees of freedom. The mean comparisons in the Clinical summary and Comprehensive comparison styles use pooled ANOVA.

#### Test Statistic and Interpretation

For a null difference of zero, **t = (M₁ − M₂) / SE_diff**, where M₁ and M₂ are the two sample means and SE_diff is the standard error of their difference. A two-sided p-value describes how often a statistic at least this extreme would occur under the null model.

Cohen's d divides the mean difference by the pooled sample SD. Interpret the original difference and confidence interval in context. Standardized effect labels alone cannot establish clinical relevance.

#### Reporting Standards

In a synthetic example, mean systolic pressure was 128.3 mmHg (SD 14.2, n = 45) in group A and 138.7 mmHg (SD 16.1, n = 48) in group B. The estimated difference A − B was −10.4 mmHg (pooled 95% CI −16.67 to −4.13), t(91) = −3.30, two-sided p = 0.0014, d = −0.68.

---

### Paired Samples T-Test

#### Purpose and Applications

The paired samples t-test (also called the dependent t-test or repeated measures t-test) compares means when the same participants are measured twice (e.g., before and after treatment) or when participants are matched in pairs.

##### Clinical examples

- Comparing blood pressure before and after medication in the same patients
- Comparing tumor biomarker levels at diagnosis and after chemotherapy
- Comparing measurements in matched case-control pairs

#### When to Use

Measurements must be linked within each pair, and pairs must be independent. State which measurement is subtracted and how many pairs have both measurements.

#### Assumptions

Assess the distribution of **within-pair differences**. Check for extreme differences and whether the normal model for differences is adequate for the sample size. Examining each time point separately cannot answer that question.

#### Test Statistic and Interpretation

For a null mean change of zero, **t = M_diff / (SD_diff / √n)**. Both the mean and sample SD are computed on the differences within the n complete pairs. The paired effect size **d_z = M_diff / SD_diff** uses a different denominator from an independent-groups d.

#### Reporting Standards

For 45 synthetic pairs, mean systolic pressure decreased by 11.3 mmHg (SD of the differences 15.6, 95% CI for the mean decrease 6.61 to 15.99). Taking baseline minus follow-up gave t(44) = 4.86, p < 0.001, d_z = 0.72.

---

### Mann-Whitney U Test (Wilcoxon Rank-Sum Test)

#### Purpose and Applications

The [Wilcoxon rank-sum test](https://stat.ethz.ch/R-manual/R-devel/library/stats/html/wilcox.test.html) compares the ranks of observations in two independent groups. An example is an ordinal symptom score at a prespecified visit.

#### When to Use

Choose this test when ordering is meaningful and the question concerns whether values tend to be higher in one group. Analyses of censored survival times require methods that preserve the event and censoring information.

#### Assumptions

Observations must be independent. For interpretation as a location or median shift, the two distributions should have a common shape and spread. With other shapes, a rank difference may reflect multiple features of the distributions. Review ties and the exact or approximate method used.

#### Test Statistic and Interpretation

Pool the observations and assign ranks, averaging tied ranks. With U₁ counting the number of pairs in which group 1 exceeds group 2 plus half the ties, the signed rank-biserial correlation is **2U₁ / (n₁ × n₂) − 1**. Reversing group order reverses the sign. Using the smaller of the two U statistics loses direction.

#### Reporting Standards

State the group order, statistic convention, sample sizes and test method. In the toy example `wilcox.test(1:5, 6:10)` the first group is always lower. R reports W = 0 and two-sided exact p = 0.00794. The signed rank-biserial correlation using the convention above is −1.

---

### Wilcoxon Signed-Rank Test

#### Purpose and Applications

The paired [Wilcoxon signed-rank test](https://stat.ethz.ch/R-manual/R-devel/library/stats/html/wilcox.test.html) uses the signs and ranked magnitudes of within-pair differences.

#### When to Use

Use paired measurements when differences have meaningful magnitudes. For example, compare biomarker concentrations in the same units before and after an intervention. Arbitrary codes for ordered categories need not have meaningful numerical spacings.

#### Assumptions

Pairs must be independent. The usual signed-rank test assesses symmetry of the difference distribution around a specified center, typically zero. A rejection can also reflect asymmetry. If only the direction of change is interpretable, consider a sign test.

#### Test Statistic and Interpretation

Rank absolute nonzero differences and sum ranks according to their signs. R reports the positive rank sum V for the specified subtraction order. State how zeros and tied magnitudes were handled.

#### Reporting Standards

For five toy differences `1:5`, `wilcox.test(1:5, mu = 0)` yields V = 15 and two-sided exact p = 0.0625. All recorded differences are positive, yet the sample is too small to give a two-sided exact p-value below 0.05.

---

### One-Way Analysis of Variance (ANOVA)

#### Purpose and Applications

One-way ANOVA compares mean measurements across independent groups, such as mean cholesterol across three intervention arms.

#### When to Use

Use a quantitative outcome and one categorical group variable with two or more levels. With two groups, the pooled one-way ANOVA F statistic equals the square of the pooled two-sample t statistic.

#### Assumptions

Check independence, group-specific distributions, extreme values and variability. The usual pooled F test assumes equal group variances and normally distributed errors for its exact reference distribution. Group imbalance can exacerbate the effect of unequal variances. Consider Welch's ANOVA for unequal variances. A nonsignificant diagnostic test cannot establish that assumptions hold.

#### Test Statistic and Interpretation

The **F statistic** is the between-group mean square divided by the within-group mean square. The null hypothesis states that all group means are equal. A small p-value provides evidence of a departure somewhere among the groups. Eta-squared **η² = SS_between / SS_total** describes the fraction of the sample sum of squares associated with group membership.

#### Post-Hoc Comparisons

Plan which contrasts address the question. For all pairwise comparisons under equal variances, consider Tukey's procedure. Games–Howell accommodates unequal variances. Specify any multiplicity adjustment and report estimated differences with intervals.

#### Reporting Standards

Report group sizes, means, SDs, F with both degrees of freedom, the p-value and any planned contrasts. Reproduce a simple calculation using three synthetic groups of four observations each.

```r
arm <- factor(rep(c("A", "B", "C"), each = 4))
measurement <- c(7:10, 10:13, 15:18)
summary(aov(measurement ~ arm))
```

Here F(2, 9) = 39.2, p < 0.001. This overall result alone cannot identify which pairs differ.

---

### Kruskal-Wallis Test

#### Purpose and Applications

The [Kruskal–Wallis test](https://stat.ethz.ch/R-manual/R-devel/library/stats/html/kruskal.test.html) uses ranks across independent groups. A common application is comparison of a fully observed length of stay across several services.

#### When to Use

The outcome must be meaningfully rankable. This test can compare two or more groups. In Cross Tables, factors are usually summarized as categories. Verify how the selected style treats the variable before interpreting a rank test.

#### Assumptions

Each observation must be independent. A location-shift interpretation requires comparable distributional shapes and spreads. Unequal dispersion can complicate a median comparison. A small sample or many ties can limit the chi-square approximation.

#### Test Statistic and Interpretation

The test uses group sums of pooled ranks, accounting for ties. Under the null of identical distributions, H is approximately chi-square with k − 1 degrees of freedom for k groups. Examine distributions alongside medians and quartiles.

#### Post-Hoc Comparisons

If pairwise differences are of interest, specify a follow-up such as Dunn's test with multiplicity correction. A separate pairwise rank-sum test ranks only the two samples under comparison and can give different results.

#### Reporting Standards

For the same synthetic observations as the ANOVA example, `kruskal.test(measurement, arm)` gives tie-corrected H(2) = 9.582 and approximate p = 0.00831. Report the test actually planned and any concerns about the small groups.

---

## Tests for Categorical Outcomes

### Chi-Square Test of Independence

#### Purpose and Applications

The chi-square (χ²) test of independence examines whether two categorical variables are associated. It compares observed frequencies in a contingency table to frequencies expected under independence.

##### Clinical examples

- Testing association between treatment group (A vs. B) and treatment response (responder vs. non-responder)
- Examining relationship between smoking status (smoker vs. non-smoker) and lung cancer diagnosis (yes vs. no)
- Assessing association between disease stage (I, II, III, IV) and molecular subtype (A, B, C)

#### When to Use

Use observed counts in mutually exclusive categories. Each independent subject should contribute to one cell. In a patient-level analysis, including several blocks from one patient as independent observations can give misleading p-values.

#### Assumptions

Under independence, the expected count is **row total × column total / grand total**. Inspect these counts across the whole table. Sparse expected counts can compromise the large-sample approximation even if the grand total is large. Consider conditional exact inference or an appropriate simulation. Document any regrouping of categories and its rationale.

#### Test Statistic and Interpretation

The uncorrected Pearson statistic is **χ² = Σ [(O − E)² / E]** across cells with observed counts O and positive expected counts E. For an ordinary table with independent observations and positive margins, the reference degrees of freedom are **(rows − 1) × (columns − 1)**. Structural zeros can require a different model.

Cramér's **V = √(χ² / (n × min(rows − 1, columns − 1)))** uses the uncorrected Pearson statistic. It measures magnitude. Compare proportions to interpret direction. Pairwise tests compare distributions in selected subtables, while adjusted standardized residuals describe individual cell departures from expectations.

#### Reporting Standards

In a synthetic example, 65/100 cases responded in group A and 48/100 in group B. The uncorrected Pearson test gave χ²(1, N = 200) = 5.88, p = 0.0153, V = 0.17. Report the observed difference of 17 percentage points alongside these results.

For the 3 × 2 [grade example](12-chisqposttest.Rmd), χ²(2, N = 248) = 9.219, p = 0.00996. Three pairwise grade comparisons form the Holm family. The default residual threshold uses a separate six-cell Bonferroni correction.

---

### Fisher's Exact Test

#### Purpose and Applications

Fisher's exact test examines the association between two categorical variables when sample sizes are small or expected frequencies are low, making the chi-square approximation unreliable.

##### Clinical examples

- Testing association between treatment and rare adverse events (when events are infrequent)
- Examining relationship between rare genetic variant and disease status in small samples
- Any 2×2 contingency table with small expected cell counts

#### When to Use

Choose Fisher's test for an independent contingency table when conditional inference fits the design, especially with sparse expected counts. An exact calculation on larger tables can be expensive. If the software estimates a p-value by simulation, report the simulation method, number of samples and seed.

#### Assumptions

The cases are independent, each contributes to one cell and the test conditions on the observed marginal totals. Confirm that conditioning on the margins is appropriate for the question.

#### Test Statistic and Interpretation

For the following 2 × 2 table the conditional null distribution of the first cell count is hypergeometric.

```
         Group A   Group B   Total
Event        a         b      a+b
No Event     c         d      c+d
Total      a+c       b+d       n
```

By default the two-sided [R Fisher test](https://stat.ethz.ch/R-manual/R-devel/library/stats/html/fisher.test.html) sums conditional probabilities of tables no more probable than the observed one under the null. A simulated p-value estimates this probability.

For Group A relative to Group B the **sample odds ratio is (a × d) / (b × c)**. R's `fisher.test()` estimates the conditional odds ratio. Label the estimator and interval method. A zero denominator can make the sample ratio infinite or undefined.

#### Reporting Standards

In the [sparse example](12-chisqposttest.Rmd), events occurred in 3/20 cases in group A and 0/18 in group B. Two-sided Fisher p = 0.232. The sample odds ratio is infinite. A separate exact conditional 95% interval from R ranges from 0.38 to infinity.

In another example with 9/11 versus 6/20 responses, the sample odds ratio is 10.5. The conditional estimate is 9.61 (exact conditional 95% CI 1.41 to 117.98), two-sided Fisher p = 0.00915. The interval shows the considerable uncertainty despite the small p-value.

```r
fisher.test(matrix(c(3, 17, 0, 18), nrow = 2))
fisher.test(matrix(c(9, 2, 6, 14), nrow = 2))
```

---

## Special Considerations for Clinical Research

### Multiple Comparison Corrections

Define the family of questions and the error criterion in advance.
[Bonferroni and Holm](https://stat.ethz.ch/R-manual/R-devel/library/stats/html/p.adjust.html)
control the probability of one or more false rejections in the family.
Benjamini–Hochberg targets the expected proportion of false discoveries among
rejections under independence or suitable positive dependence.
Benjamini–Yekutieli allows more general dependence. Report all planned analyses
and clearly identify any exploratory follow-up.

### Clinical vs. Statistical Significance

A p-value does not measure clinical benefit. Report the effect in interpretable units, an appropriate interval and the clinical or research context. Compare the range of plausible effects with differences considered important for that outcome. Avoid inferring causality from an unadjusted association or equivalence from a large p-value.

### Sample Size and Power

Report how the planned sample size was chosen, including the target difference, variability, significance level, power and design assumptions. After analysis, use effect estimates and confidence intervals to describe precision. Calculating power from the observed effect adds little information beyond the test result.

---

## Implementation in ClinicoPathDescriptives

- [Cross Tables](09-crosstable.Rmd) compares unweighted independent observations. Publication-ready uses rank tests even when displaying means and switches from Pearson to Fisher if an expected count falls below 5. Only that style supports `p_adjust`. Clinical summary and Comprehensive comparison use pooled ANOVA for `cont = "mean"` and Kruskal–Wallis for `"median"`. Both allow Pearson or Fisher. Clinical summary uses Yates correction for 2 × 2 chi-square tests. NEJM, Lancet and Quartile summary use an F test on ranks and uncorrected Pearson.
- [Chi-Square Post-Hoc Tests](12-chisqposttest.Rmd) in automatic mode uses uncorrected Pearson overall and switches to Fisher for pairwise tables with any expected count below 5. `testSelection = "fisher"` requests Fisher overall and for pairs. Read the method actually reported. Pairwise testing requires overall p below `sig` and at least one dimension with three or more levels. **Disable dataset weights before using Counts** and verify the analyzed total.
- [Summary of Continuous Variables](03-summarydata.Rmd) provides unweighted descriptive statistics. `distr = TRUE` adds a table with Shapiro–Wilk, skewness and Pearson kurtosis where defined.
- [Summary of Categorical Variables](03-reportcat.Rmd) uses recorded and total denominators, incorporating positive dataset weights when present.
- [Table One](02-tableone.Rmd) describes the whole cohort without inferential tests. Active frequency weights can cause rows to be replicated.

Paired and repeated-measures tests, Welch's tests, Levene's test, Cohen's d, eta-squared and post-hoc tests after ANOVA or Kruskal–Wallis require separate analyses.

### Worked example

```r
library(ClinicoPathDescriptives)
data("histopathology", package = "ClinicoPathDescriptives")

# Continuous and categorical variables compared between two groups
cross_result <- crosstable(
  data = histopathology,
  vars = c("Age", "LVI", "Grade_Level"),
  group = "Group",
  sty = "finalfit",
  cont = "mean",
  pcat = "chisq"
)
cross_result$finalfitTable$asDF

# Compare grades across groups using the same two categorical variables
posthoc_result <- chisqposttest(
  data = histopathology,
  rows = "Grade_Level",
  cols = "Group",
  posthoc = "holm", exp = TRUE
)
posthoc_result$chisqTable$asDF
posthoc_result$posthocTable$asDF
```

The grade association appears in both outputs. These are two presentations of the same evidence. The Holm adjustment above covers the three grade pairs only.

---

## Summary Checklist

Review these items before reporting the analysis.

- [ ] You understand your research question and hypotheses
- [ ] You have selected the appropriate test for your data type and design
- [ ] You have checked all relevant assumptions
- [ ] You understand what the test statistic and p-value mean
- [ ] You have calculated appropriate effect sizes
- [ ] You can interpret results in clinical context
- [ ] Your report includes all necessary information (descriptives, test results, effect sizes, assumption checks)

---

## References

Fisher RA. On the Interpretation of χ² from Contingency Tables, and the Calculation of P. *Journal of the Royal Statistical Society*. 1922;85(1):87-94. doi:10.2307/2340521

Kruskal WH, Wallis WA. Use of Ranks in One-Criterion Variance Analysis. *Journal of the American Statistical Association*. 1952;47(260):583-621. doi:10.1080/01621459.1952.10483441

Mann HB, Whitney DR. On a Test of Whether one of Two Random Variables is Stochastically Larger than the Other. *Annals of Mathematical Statistics*. 1947;18(1):50-60. doi:10.1214/aoms/1177730491

Neely JG, Stewart MG, Hartman JM, et al. Tutorials in clinical research: Part VI. Descriptive statistics. *Laryngoscope*. 2002;112(9):1541-1549. doi:10.1097/00005537-200209000-00002

Welch BL. The Generalization of 'Student's' Problem when Several Different Population Variances are Involved. *Biometrika*. 1947;34(1-2):28-35. doi:10.1093/biomet/34.1-2.28

Wilcoxon F. Individual Comparisons by Ranking Methods. *Biometrics Bulletin*. 1945;1(6):80-83. doi:10.2307/3001968

---

*This reference guide accompanies the ClinicoPathDescriptives package to support rigorous statistical analysis in clinicopathological research.*
