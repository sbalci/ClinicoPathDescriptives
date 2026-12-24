# Single Variable Quality Check (`checkdata`) - Comprehensive Guide

## Overview

The **Single Variable Quality Check** module provides comprehensive data quality assessment for individual variables in clinical and pathological research datasets. This tool performs automated quality screening to identify potential data issues before statistical analysis.

The **letter grade** is a heuristic. The point deductions and clinical
thresholds are fixed. The user can change the rare-category threshold,
the minimum absolute mean for reporting CV and the scale for outlier screening.
Review the component penalties and original measurements before using the
summary in a report.

In `checkdata_test.omv`, select the `study_site` analysis to see the extra
tables and explanation panels. Compare it with `age_perfect` and
`alt_high_outliers`, then enable **Data patterns** for a numeric variable.
See the [worked examples](01-comprehensive-data-quality.Rmd).

---

## Key Features

### 1. **Multi-Method Outlier Detection**

- Three complementary rules use the same observations.
  - **Z-score** (|z| > 3): Distance from the mean in sample SD units
  - **IQR method** (1.5×IQR rule): Fences based on the sample quartiles
  - **Modified Z-score (MAD)** (|M| > 3.5): Distance from the median in scaled MAD units
- **Consensus approach**: At least two capable methods must agree for n ≥ 10
- **Informative mode**: Single-method flags shown for small samples (n=4-9), or when fewer than two methods are capable (Z-score cannot exceed 3 below n = 11; MAD can be zero), with clear warnings; these flags are not scored. Fewer than 4 complete values: no outlier screening
- **Transformation support**: Log or square-root transformation for right-skewed data

### 2. **Missing Data Pattern Analysis**

- **Statistical runs test** with p-values for clustering/alternating patterns
- A check for missingness concentrated in the last quarter of rows, with a Wilson interval for the missing rate in that quarter
- **Percentage bands** for the amount of missing data
- **No formal MCAR test**: Little's MCAR test is multivariate and cannot be computed from one variable; the optional *MCAR testability explanation* states this limitation in the output
- All methods labeled as **heuristic** with limitations disclosed

### 3. **Distribution Analysis**

- Central tendency (mean, median) with symmetry assessment
- Variability metrics:
  - **SD**: Standard deviation
  - **MAD**: Median absolute deviation (robust)
  - **IQR**: Interquartile range (robust)
  - **CV**: Coefficient of variation (with stability guard)
- **CV suppression**: When |mean| < threshold (default 0.01) to avoid instability
- Skewness and shape interpretation

### 4. **Clinical Plausibility Checks**

- Applied when the variable **name** identifies the measurement:
  - Age (years)
  - Weight (assumed kg)
  - Height (cm or m, inferred from the name or the median)
  - Hemoglobin and creatinine (SI vs traditional units, inferred from the name or the median)
- Verify units against the source before interpreting the rule
- Can be enabled/disabled globally

### 5. **Categorical Variable Analysis**

- **Entropy-based balance index** with maximum entropy context
- **Rare category detection** (configurable threshold, default 5%)
- Reports how many categories are below the threshold and their smallest count, with a reminder to check expected cell counts before a chi-squared test
- Frequency distribution with duplicate detection

### 6. **Heuristic Quality Score**

- **Transparent component scoring**:
  - Missing Data: max 40 pts penalty
  - Outliers: max 30 pts penalty
  - Variability: max 25 pts penalty
  - Clinical Checks: max 20 pts penalty
  - Sample Size: max 30 pts penalty
- **Letter grade bands** (no false precision):
  - A: Excellent (90-100)
  - B: Good (80-89)
  - C: Fair (70-79)
  - D: Poor (<70)
- Clear disclaimer: **"NOT a validated metric"**

---

## Configuration Options

### Display Options

- **Outlier analysis** (`showOutliers`, default on): Multi-method outlier detection
- **Distribution analysis** (`showDistribution`, default off): Descriptive statistics
- **Duplicate analysis** (`showDuplicates`, default off): Repeated values (numeric) or category frequencies (categorical)
- **Data patterns** (`showPatterns`, default off): Missing data and value patterns. A numeric variable with at most 10 distinct values gets a "Distinct Values" row advising that a coded or graded variable (grade, stage, score) be analyzed as ordinal or nominal; whole-number measurements such as age do not trigger it
- **Natural-language summary** (`showSummary`), **About this analysis** (`showAbout`), **Caveats & assumptions** (`showCaveats`): Optional explanatory panels, default off

### Advanced Settings

#### Outlier Detection

- **Transformation** (default: None)
  - None: Use raw data
  - Log transform: For right-skewed distributions (requires all positive values)
  - Square root transform: For moderate right skew (requires non-negative values)
  - If the data do not meet the requirement, the transform is not applied, a notice says so, and detection runs on the raw values
  - With no transform selected, a high raw outlier rate on a right-skewed variable is re-checked on the log scale, or on the square-root scale when the variable contains zeros (for example Ki-67 %, counts); if the rate drops, the outlier penalty is suppressed and the report names the transform to enable

#### Variability Assessment

- **Minimum Mean for CV** (default: 0.01)
  - Suppress coefficient of variation when |mean| below this threshold
  - Prevents reporting unstable CVs for data centered near zero
  - Interpret the threshold in the same units as the measurement

#### Categorical Analysis

- **Rare Category Threshold** (default: 5%, range: 0.1-20%)
  - Percentage below which categories are flagged as rare
  - A small share does not by itself mean small expected cell counts (4% of 10,000 is 400); the output reports the count and leaves that check to you
  - Adjust based on downstream analysis plans

#### Clinical Validation

- **Enable Clinical Plausibility Checks** (default: true)
  - Toggle all context-specific validation (age, weight, height, labs)
  - Disable for non-clinical variables to avoid false flags

#### Missing Data Analysis

- **MCAR testability explanation** (`mcarTest`, default: off)
  - Adds a statement that the missingness mechanism cannot be tested formally from a single variable
  - No MCAR test is performed by this analysis; Little's MCAR test for numeric variables is available in **Multi-Variable Visual Quality** (`dataquality`)

---

## Interpreting Results

### Outlier Detection Tables

#### Method Summary Table

Shows each detection method's performance:

- **Method**: Detection approach used
- **Threshold**: Criterion applied
- **Outliers Found**: Count per method
- **Note**: Method characteristics and limitations

**Interpretation**:

- Compare the rows flagged by each method. Equal counts can describe different rows
- Check whether ties have disabled MAD or the IQR rule. On varying data the IQR rule is withheld for zero IQR or when more than two thirds of values coincide
- Assess skewness and the measurement scale before choosing a transformation

#### Consensus Outliers Table (n>=10)

Shows points flagged by >=2 methods:

- **Row** — Position in the analyzed data. After filtering, check the record identifier against the spreadsheet
- **Value**: Observed value
- **Z-Score**: On transformed scale if transformation applied
- **Z-score, IQR, MAD flags**: Yes = flagged, - = not flagged
- **Severity**: Based on the magnitude of the Z-score (or the modified Z-score), with a note on how many methods flagged the value

**Severity Levels**:

- Mild: 2 < |score| <= 2.5
- Moderate: 2.5 < |score| <= 3
- High: 3 < |score| <= 3.5
- Very High: 3.5 < |score| <= 4
- Extreme: |score| > 4

**Detail in Parentheses**:

- "flagged by 2 of 3 methods" = consensus from 2 of 3 methods
- "magnitude by Z on the log scale" = severity assessed after log transformation (flagged values are still shown on the original scale)

#### Informative-only mode (4–9 observations or fewer than two usable rules)

For small samples, single-method flags shown with warning:

- **"Informative only (n<10)"**: Not statistically robust
- Use for data-entry error detection only
- Do not treat as validated outliers
- Consider manual review of flagged values

**Action**:

- Investigate high-severity consensus outliers
- Verify single-method flags in small samples manually
- Consider transformation if only Z-score flags points in skewed data
- Document outlier handling decisions

---

### Missing Data Analysis

#### Missing Data Table

- **Metric**: Aspect measured
- **Value**: Observed statistic
- **Interpretation**: Contextual explanation

**Key Metrics**:

- **Missing %**: Overall missingness rate
- **Pattern**: Clustering/alternating/random (with p-value if n>=5 each)
- **Dropout**: Share of the missing values that fall in the last quarter of rows, and the last-quarter missing rate (with 95% CI)
- **MCAR Note**: Explanation of why no formal test is possible, if enabled

**Interpretation Guidelines**:

The labels in the output describe the proportion missing. They do not
validate a complete-case analysis or select an imputation method.

| Missing % | Module label | Missingness penalty |
|---|---|---:|
| 0 | Excellent | 0 |
| Above 0 through 5 | Good | 0 |
| Above 5 through 15 | Acceptable | 5 |
| Above 15 through 30 | Concerning | 15 |
| Above 30 through 50 | Poor | 25 |
| Above 50 | Poor | 40 |

Recode special missing-value codes before comparison. In R, `checkdata`
treats empty and whitespace-only category labels as missing. `dataquality`
can keep them as recorded values. The literal label `"NA"` differs from an
actual missing value.

**Pattern Interpretation**:

- **"Heuristic: Missing pattern consistent with randomness (runs test p=0.450; ...)"**: No clustering or alternation detected along the row order. This does not establish MCAR
- **"Heuristic: Missing data appears clustered (runs test p=0.020, ...)"**: Fewer runs than expected. Check the ordering and collection context
- **"Heuristic: Likely dropout pattern (60% of missing values fall in the last quarter of rows; last-quarter missing rate ..., 95% CI: ...)"**: End-loaded missingness
- **"Heuristic: Insufficient data ... for runs test (need >=5 each)"**: Fewer than 5 missing or fewer than 5 complete values

All of these assume that the row order is meaningful (for example chronological).

**Action**:

- Verify the row order, the collection schedule and the number of visits due.
- Compare missingness across sites and groups. Clustering can reflect the sort order.
- Establish whether apparent dropout reflects actual loss to follow-up.
- Document the impact on the intended analysis and evaluate sensitivity to plausible assumptions.

---

### Distribution Analysis

#### For Numeric Variables

**Central tendency**

Compare mean and median with the histogram, quantiles and skewness.
Equal means and medians alone cannot establish symmetry. Neither statistic
can establish normality.

**Variability**:

- **SD**: Absolute spread (same units as data)
- **MAD**: Robust spread (resistant to outliers, use when outliers present)
- **IQR**: Robust range (25th to 75th percentile)
- **CV**: Relative variability (only shown if |mean| >= threshold)

Interpret CV only on a suitable ratio scale with a stable mean. Between-patient
variation does not measure laboratory repeatability. For an assay precision
study, use appropriate replicate measurements and a prespecified design.

**When CV is Suppressed**:

- Message: "CV suppressed: |mean| < 0.01"
- Reason: Mean near zero makes CV unstable/misleading
- Alternative: Use MAD or IQR for spread assessment

**Skewness**:

| Value | Interpretation | Recommendation |
|-------|----------------|----------------|
| -0.5 to 0.5 | Small sample skewness | Inspect tails and consider model assumptions |
| 0.5 to 1 or -1 to -0.5 | Moderate skew | Consider transformation or robust methods |
| >1 or <-1 | Highly skewed | Consider transformation or rank-based methods |

**Action**:

- For skewed positive data, compare raw and log-scale screening when the measurement process supports this
- Report MAD or IQR as additional measures of spread
- Check distribution plots before parametric tests

#### For Categorical Variables

**Category Balance Index (Entropy)**:

- Shows: "2.45 of 3.00 max entropy; well balanced"
- **High balance** (>0.8): Categories roughly equal
- **Moderate** (0.6-0.8): Some imbalance
- **Low** (<=0.6): Dominated by few categories

The Data Patterns table and the Quality Assessment Summary give one verdict from the same index: 0.6 or below is "Severe category imbalance detected", above 0.6 up to 0.8 is "Moderate category imbalance", and above 0.8 is "Categories reasonably balanced". An ordinary split raises no warning.

**Rare Categories**:

- Flagged if frequency < threshold% (default 5%)
- Message: for example "2 categories are below 5.0% of complete cases (smallest count 3). Check expected cell counts before a chi-squared test."
- Review expected counts in the planned table. Combine categories only when there is a substantive reason for the grouping.

---

### Heuristic Quality Score

**Score Breakdown** (illustrative layout; 100 - 15 - 5 = 80):

```
Scoring breakdown (shows penalty applied / maximum penalty):
• Missing Data:      -15 / 40 pts  (Missing 22.3%)
• Outliers:          - 0 / 30 pts  (Outlier rate 3.3%)
• Variability:       - 0 / 25 pts
• Clinical Checks:   - 5 / 20 pts  (1 plausibility check failed)
• Sample Size:       - 0 / 30 pts  (n=150)
                     ────────────────
Heuristic grade:     B - Good (80-89)
```

**Interpretation**:

| Grade | Score Band | Interpretation | Action |
|-------|------------|----------------|--------|
| A | 90-100 | Excellent (by heuristic rules) | Check all components, including clinical flags |
| B | 80-89 | Good with minor issues | Investigate any failed checks |
| C | 70-79 | Quality concerns detected | Review specific issues, consider cleaning |
| D | <70 | Significant quality issues | Caution: Analysis may produce unreliable results |

**Critical Warnings**:

⚠️ **This is NOT a validated metric**

Penalties: missing data > 5% / > 15% / > 30% / > 50% cost 5 / 15 / 25 / 40 points; a consensus outlier rate > 5% / > 10% / > 15% costs 10 / 20 / 30; a constant variable costs 25; each failed plausibility check costs 5 (at most 20); fewer than 50 / 30 / 10 complete values cost 5 / 15 / 30.

- Arbitrary thresholds and penalty weights
- Not suitable for regulatory submissions as-is
- Cannot replace domain expertise
- Different contexts may need different thresholds

**Action Based on Grade**:

**Grade A**:

- Document the checks actually performed in the methods section
- Verify any consensus outliers first: a rate at or below 5% carries no penalty, so the summary can show Grade A and still tell you to check flagged values
- Review plausibility warnings even if the narrative says no issue was found. One failed rule can leave 95 points and grade A
- Consider as baseline for ongoing monitoring

**Grade B**:

- Note specific issues in study limitations
- Perform sensitivity analyses
- Monitor quality trends if ongoing data collection

**Grade C**:

- Review component penalties to identify main issues
- Implement targeted data cleaning
- Consult with statistician/data manager
- Document all cleaning decisions

**Grade D**:

- Investigate root causes (systematic issues in collection?)
- Consider feasibility of salvaging data
- Consult senior investigator before analysis
- May need additional data collection

---

### Clinical Plausibility Checks

The module recognizes some variable names, including `age`, `weight`,
`height`, `hemoglobin`, `hgb`, `hb` and `creatinine`. The ranges below
describe the module's screening rules. They are **not clinical reference
intervals**. Age is screened in years. A label indicating hours skips
that check. Height accepts centimetres or metres, including `Height (meters)`.
Creatinine in mg/L is divided by ten for comparison with the mg/dL rule.
Always check the source units. Disable `clinicalValidation` if the units or
population are unsuitable.

**Age**:

- Negative values → "biologically impossible"
- >120 years → "verify data accuracy (threshold: 120)"
- Ages strictly between 0 and 1 trigger a unit check when every age of at least 1 is a whole number

**Weight** (assumed kg):

- <2 kg or >200 kg → "verify units or data entry" / "verify accuracy"
- Not judged by this rule: columns whose name marks a change (weight loss, weight gain), a specimen or organ weight, a birth weight, or pounds/grams (`lb`, `lbs`, `g`)
- Pounds stored under a plain "weight" name are not recognized; they are judged against the kg limits

**Height**:

- Both abbreviations (`cm`, `m`) and the corresponding metric unit names specify the unit. Without either, a median above 10 implies cm. The screening interval for cm is 50–250
- In meters the interval is 0.5–2.5 m
- A column named "Height in cm" is assessed; "Height (in)", inches or feet is not

**Lab Values**:

- **Hemoglobin**:
  - Treated as g/L when the name says so or the median is above 25: plausible range 30-200 g/L
  - Otherwise g/dL: plausible range 3-20 g/dL
### Creatinine units

The creatinine screen uses the same **heuristic** in all four units. Its
inclusive range is 0.3–10 mg/dL, equivalent to 3–100 mg/L, 26.52–884 µmol/L
or 0.02652–0.884 mmol/L. The [National Kidney Foundation](https://www.kidney.org/recommendations-implementing-ckd-epi-2021-race-free-egfr-calculation-guidelines-clinical)
gives the conversion of 1 mg/dL to 88.4 µmol/L. The module uses these
limits to prompt a data review. Consult the laboratory's reference interval
for clinical interpretation. Results retain the original measurement units.

An explicit unit in the column name takes priority. Without one, the analysis
assumes µmol/L when the median exceeds 20 and mg/dL otherwise. Check the
source dictionary before accepting this assumption. For example, the same
measurement recorded as 0.31 mg/dL or 27.404 µmol/L passes this screen.
A valid extreme value can trigger a warning, even alongside a grade of A.

**False Positives/Negatives**:

- **Pediatric populations**: May flag normal child weights/heights
- **ICU/extreme cases**: May flag valid extreme values
- **Mixed units in dataset**: The unit inferred from the median may be wrong
- **Assay differences** — Check the reference information for the actual measurement method

**Action**:

- Review flagged values in clinical context
- Disable the checks if the inferred unit is wrong
- Check protocol-specific ranges separately and document their source
- Disable clinical checks for non-clinical variables

---

## Best Practices

### Before Running Analysis

1. **Understand Your Data**:
   - Know expected ranges for clinical variables
   - Identify which variables need specific units
   - Anticipate potential outliers (e.g., rare diseases)

2. **Configure Appropriately**:
   - Adjust rare category threshold based on analysis plan
   - Consider transformation for known skewed variables

3. **Review Variable Types**:
   - Ensure numeric variables are not stored as categorical
   - Check date variables are properly formatted
   - Verify factor levels are meaningful

### Interpreting Results

1. **Outliers**:
   - ✅ **Do**: Investigate consensus outliers (>=2 methods)
   - ✅ **Do**: Consider transformation for right-skewed data
   - ❌ **Don't**: Automatically remove all flagged points
   - ❌ **Don't**: Trust informative-only flags for n<10 without verification

2. **Missingness**:
   - ✅ **Do**: Assess patterns statistically (runs test p-values)
   - ✅ **Do**: Report the final-quarter missing rate with its confidence interval
   - ❌ **Don't**: Accept heuristic patterns as definitive MCAR/MAR/MNAR
   - ❌ **Don't**: Select an imputation method from the percentage missing alone

3. **Quality Score**:
   - ✅ **Do**: Review component breakdown for specific issues
   - ✅ **Do**: Use grade as screening tool, not final verdict
   - ❌ **Don't**: Report score in publications without caveats
   - ❌ **Don't**: Use grade for regulatory decision-making

4. **Clinical Checks**:
   - ✅ **Do**: Verify flagged values in source data
   - ✅ **Do**: Disable the checks when the inferred unit or the population does not fit
   - ❌ **Don't**: Assume all flags are true errors
   - ❌ **Don't**: Apply checks to non-clinical variables

### After Quality Assessment

1. **Document Findings**:
   - Record quality issues identified
   - Note any data cleaning performed
   - Save quality check results with raw data

2. **Plan Analysis**:
   - Choose a method justified by the target analysis and missingness assumptions
   - Select robust methods if outliers/skewness present
   - Consider sensitivity analyses for quality concerns

3. **Report Transparently**:
   - Describe quality assessment in methods
   - Report % missing, outliers detected, skewness
   - Acknowledge limitations from quality issues

---

## Common Scenarios

### Scenario 1: Right-Skewed Lab Values with Outliers

**Symptoms**:

- High skewness (>1)
- Only Z-score flags outliers, IQR/MAD don't
- Large CV (>50%)

**Actions**:

1. Verify that every value is positive and a log scale is meaningful.
2. Re-run with **Outlier Transform** set to **Log** and compare the flagged rows.
3. Check the original laboratory measurements, units and any reporting limits.
4. Choose the scale for any subsequent model separately.

The transformation changes the outlier calculation. The main distribution
table still describes the original observations. The `crp_log_transform`
column in `checkdata_test.omv` provides a practice example.

### Scenario 2: Small Sample (n=7) with Potential Errors

**Symptoms**:

- Table shows "Informative only (n<10)"
- Single-method flags present
- Need early QC

**Actions**:

1. Note informative-only status
2. Manually review all flagged values in source data
3. Cross-check with clinical plausibility
4. Document verification process
5. Do NOT report as statistically validated outliers

**Example**:

```
Informative flags (n=7):
- Row 3: Value 250 (- Z-score, Yes IQR, Yes MAD)
  → Strong signal, verify in source
- Row 5: Value 85 (- Z-score, Yes IQR, - MAD)
  → Verify the source even when only one rule flagged the value

The Z-score column cannot flag anything here: with n values the largest
possible |z| is (n-1)/sqrt(n), which first exceeds 3 at n = 11.
```

### Scenario 3: High Missing Rate with Dropout Pattern

**Symptoms**:

- Missing %: 35%
- Pattern: "Heuristic: Likely dropout pattern (60% of missing values fall in the last quarter of rows; ...)"
- Quality Grade: C

**Actions**:

1. Investigate why missingness concentrates at end
2. Verify whether participants actually dropped out and document any known reasons
3. Plan an appropriate method for the missing values:
   - Multiple imputation or mixed models under a missing-at-random assumption
   - Avoid last-observation-carried-forward unless the protocol requires it
4. Perform sensitivity analysis with complete-case vs imputed
5. Report missingness mechanism assessment

### Scenario 4: CV Suppressed Due to Mean Near Zero

**Symptoms**:

- Message: "CV suppressed: |mean| < 0.01"
- Mean: 0.003, SD: 0.12
- Data are difference scores or changes

**Actions**:

1. Use **MAD** or **IQR** for spread assessment
2. Do NOT force CV calculation (unstable)
3. Report: "Median [IQR] = 0.002 [0.001, 0.008]"
4. Consider if ratio-scale interpretation is appropriate

### Scenario 5: Clinical Check False Positives (Pediatric Data)

**Symptoms**:

- Many weight/height plausibility flags
- Data from pediatric population
- Units are correct (kg, cm)

**Actions**:

1. **Disable clinical validation** if flags are expected
2. Alternatively: Manually review flagged values
3. Document population characteristics: "pediatric cohort ages 2-10"
4. Consider stratified quality checks by age group

---

## Limitations and Caveats

### Outlier Detection

**Assumptions**:

- Extreme observations influence the sample mean and SD used in Z-scores.
- IQR and MAD use robust summaries, but a long tail can still generate many flags.
- Each rule uses the same data, so their votes are dependent.

**Limitations**:

- n<10: Informative only, not robust
- Any flagged value may reflect genuine biological variation
- Skewed data without transform: Z-score over-flags high values

**Mitigation**:

- Compare scales where a transformation is meaningful
- Check whether at least two rules were available before interpreting consensus
- Investigate clinical context of flagged values

### Missingness Patterns

**Assumptions**:

- The runs test compares the observed sequence with random arrangements of the same counts
- The final-quarter heuristic requires a meaningful ordering, such as collection time
- The last quarter of rows used for the dropout check is an arbitrary choice

**Limitations**:

- Cannot definitively prove MCAR vs MAR vs MNAR
- Runs test p-value is exact for small groups (20 or fewer in the smaller group) and a normal approximation otherwise
- Pattern may be spurious in very small samples

**Mitigation**:

- Label all assessments as heuristic
- For a formal test, use Little's MCAR test in Multi-Variable Visual Quality (`dataquality`)
- Report the confidence interval for the final-quarter missing rate
- Complement with subject-matter knowledge

### Quality Score

**Assumptions**:

- Penalty weights (40, 30, 25, 20, 30) are arbitrary
- Thresholds (e.g., >50% missing = 40 pts) are rules-of-thumb
- Letter grades based on conventional 90/80/70 cutoffs

**Limitations**:

- NOT validated against external criteria
- Context-dependent (clinical trials vs observational)
- Fixed unequal penalty weights may not suit the study

**Mitigation**:

- Show component breakdown for transparency
- Use as screening tool only
- Apply clinical judgment to final decision
- Do not report grade without caveats

### Clinical Plausibility

**Assumptions**:

- Hard-coded ranges (e.g., age >120, hemoglobin 3-20 g/dL)
- Measurement recognized from the variable name; unit inferred from the name or the median (heuristic)
- Adult-oriented limits

**Limitations**:

- May fail for pediatric, ICU, or diverse populations
- Cannot detect all unit errors (e.g., mmHg vs kPa for BP)
- No custom range specification

**Mitigation**:

- Manually review flagged values in clinical context
- Disable checks for non-clinical variables
- Document population characteristics

---

## Technical Details

### Statistical Methods

#### Runs Test for Missingness

- **Wald-Wolfowitz runs test**
- Null hypothesis: Missing pattern is random
- Test statistic: z = (R - E[R]) / SE[R]
  - R = observed runs
  - E[R] = 2×n₁×n₂ / (n₁+n₂) + 1
  - SE[R] = √[(2n₁n₂(2n₁n₂ - n)) / (n²(n-1))]
- Two-tailed p-value from the standard normal when both groups have more than 20 observations; the exact discrete (Swed-Eisenhart) distribution when the smaller group has 20 or fewer
- Needs at least 5 missing and 5 complete values
- **Limitation**: Assumes the row order is meaningful

#### Wilson Score Confidence Interval (Dropout)

- Evaluated when at least 3 values and more than 10% of rows are missing
- p̂ is the missing rate in the last quarter of rows (n = number of rows in that quarter); a one-sided exact hypergeometric test compares it with the earlier rows
- For proportion p̂ with n observations:
- Center = (p̂ + z²/2n) / (1 + z²/n)
- Half-width = z × √[p̂(1-p̂)/n + z²/(4n²)] / (1 + z²/n)
- z = 1.96 for 95% CI
- More accurate than normal approximation for small n

#### Modified Z-Score (MAD-based)

- M_i = 0.6745 × (x_i - median) / MAD, with MAD = median(|x_i - median|) (Iglewicz & Hoaglin, 1993)
- Equivalently M_i = (x_i - median) / (1.4826 × MAD); 1.4826 ≈ 1/0.6745 is the consistency factor for the normal distribution and is applied once
- Unavailable when MAD = 0
- Threshold: |M_i| > 3.5
- Scaled MAD is used once when calculating the score

#### Entropy Balance Index

- H = -∑ p_i × log₂(p_i)
- H_max = log₂(k) for k categories
- Balance = H / H_max ∈ [0, 1]
- 1 = perfect balance, 0 = one category dominates

### Sample Size Considerations

| Analysis | Minimum n | Illustrative larger sample | Note |
|----------|-----------|---------------|------|
| Outlier detection (consensus) | 10 | 30+ | 4-9 = informative only; Z-score needs n >= 11 |
| Runs test (missingness) | 5 missing + 5 complete | 20+ | Exact when the smaller group has at most 20 values |
| Dropout CI | 3 missing and >10% missing | 20+ | Wilson interval for the final-quarter missing rate |
| Skewness | 3 | 20+ | Unstable for very small n |
| CV calculation | 2 | 10+ | Requires mean stability |

### Transformation Details

**Log Transform**:

- Applied: log(x) for all x > 0
- Not applied if any x <= 0: a notice reports how many values are zero or negative, and detection runs on the raw values
- Use for: Right-skewed, multiplicative processes (e.g., biomarkers)

**Square Root Transform**:

- Applied: √x for all x >= 0
- Not applied if any x < 0: a notice says so, and detection runs on the raw values
- Use for: Moderate right skew, count data, Poisson-distributed

**Scale Notation**:

- Severity assessed on transformed scale
- Original values displayed in table
- Severity detail such as "flagged by 2 of 3 methods; magnitude by Z on the log scale" indicates transformation

---

## Frequently Asked Questions

### Q1: Should I remove all flagged outliers?

**A**: No. Outlier detection identifies *potential* data quality issues or extreme but valid values.

**Action**:

1. Investigate consensus outliers (>=2 methods)
2. Verify in source documents
3. Assess clinical plausibility
4. Consider:
   - Data entry error → Correct
   - Valid extreme value → Keep
   - Unresolved value → Query the source and follow the study protocol
5. Document all decisions

### Q2: My quality grade is C. Can I still analyze the data?

**A**: Yes, with caveats. Grade C = "quality concerns detected" (by heuristic rules).

**Action**:

1. Review component breakdown to identify specific issues
2. Address critical issues (e.g., >50% missing → reconsider whether the variable can be used)
3. Plan sensitivity analyses
4. Report quality concerns in study limitations
5. Consult statistician for appropriate methods

Grade D (<70) requires more serious consideration of data validity.

### Q3: Why is CV suppressed when my mean is 0.005?

**A**: Coefficient of variation is unstable when mean is near zero (creates very large or undefined ratios).

**Explanation**:

- CV = SD / |mean| × 100%
- When mean ≈ 0, small changes cause huge CV swings
- Example: mean=0.001, SD=0.01 → CV=1000%

**Action**:

- Use MAD or IQR for spread assessment
- Report median [IQR] instead of mean ± SD
- Consider if ratio-scale interpretation makes sense for your data

### Q4: Informative-only mode shows 4 outliers in my n=8 sample. What does this mean?

**A**: Single-method flags are shown for QC, but **not statistically robust**.

**Explanation**:

- n<10: Outlier methods become unreliable
- Consensus (>=2 methods) not required to detect obvious errors
- Goal: Early detection of data-entry mistakes

**Action**:

1. Manually review all 4 flagged values in source data
2. Check for typos (e.g., 250 instead of 25.0)
3. Verify clinical plausibility
4. Do NOT report as "statistically validated outliers"
5. If collect more data, re-check with full sample

### Q5: Clinical checks flag many values, but they're correct. What should I do?

**A**: Clinical plausibility checks may not suit your specific population.

**Common scenarios**:

- Pediatric data (weight/height outside adult ranges)
- ICU patients (extreme but valid lab values)
- Measurements obtained with different assay methods or units
- Specialized cohorts (e.g., elite athletes)

**Action**:

1. **Option 1**: Disable clinical validation entirely
2. **Option 2**: Manually review and document flagged values as expected for your population

### Q6: Can I use this quality score in my manuscript?

**A**: With substantial caveats only. Not suitable as primary quality metric.

**Acceptable**:

- "Data quality screening performed using heuristic scoring (grades A-D based on automated rules for missingness, outliers, sample size). All variables achieved grade B or higher."
- Report specific components: "Missing data ranged from 0-15% across variables"

**Not Acceptable**:

- "Data quality validated with grade A score"
- Using score for regulatory submission without additional validation
- Claiming score is externally validated

**Better Approach**:

- Report component metrics directly (% missing, # outliers, skewness)
- Use established quality frameworks (STROBE, RECORD, etc.)
- Quality score is for internal screening, not publication

### Q7: What's the difference between MAD and SD for spread?

**A**: Both measure spread, but MAD is robust to outliers.

| Metric | Calculation | Sensitive to Outliers? | Use When |
|--------|-------------|------------------------|----------|
| SD | √[∑(x-mean)²/(n-1)] | Yes (heavily) | Normal data, no outliers |
| MAD | median(\|x-median\|) × 1.4826 | No (resistant) | Skewed data, outliers present |

**Example**:

```
Data: 10, 12, 11, 13, 10, 95 (outlier)
SD = 34.2 (inflated by outlier)
MAD = 2.2 (1.5 before the 1.4826 scaling; unaffected by outlier)
```

**Action**:

- If outliers present: Report MAD
- If normal distribution: Report SD
- Can report both for transparency

### Q8: The runs test says "random" but I know data collection had issues. Why?

**A**: Statistical tests have limited power, especially with small samples or subtle patterns.

**Explanation**:

- Runs test detects obvious clustering/alternating
- May miss: Block missingness (e.g., weekends), periodic patterns, subtle biases
- n<20: Low power to detect patterns

**Action**:

- Complement statistical test with:
  - Visual inspection of missingness over time/ID
  - Review of data collection logs
  - Subject-matter knowledge
- Label assessment as heuristic
- Report known issues regardless of test result

---

## Reporting Quality Assessment Results

These examples use invented results. Substitute the actual evidence,
record the measurement units and report only checks you performed.

### In Methods Section

**Minimal**:
> "Data quality was assessed for all variables using automated screening. We documented missingness by group and visit and checked consensus flags against source records. We retained verified extreme observations."

**Comprehensive**:
> "We performed comprehensive single-variable quality assessment using a multi-method approach. Missing data patterns were evaluated using Wald-Wolfowitz runs tests (α=0.05) and quantified with descriptive statistics. Outliers were detected using three complementary methods (Z-score |z|>3, IQR 1.5×IQR rule, Modified Z-score |M|>3.5); consensus outliers (flagged by >=2 methods) were investigated for data entry errors and clinical plausibility. For prespecified positive measurements we repeated the screen on the log scale. Heuristic quality scoring (A-D grades) was used for internal screening but not as a validated quality metric. [Specific details of quality issues and resolutions]."

### In Results Section

**Minimal**:
> "All variables had <15% missing data. Three outliers were identified and verified as data entry errors (corrected), and 2 extreme but valid values were retained."

**Comprehensive**:
> "Data quality assessment identified the following: Missing data ranged from 0-22% across variables (median 3.2%); runs tests did not indicate clustered or alternating missingness for any variable (all p>0.05). Outlier detection (consensus approach) identified 14 potential outliers across 8 variables; manual review confirmed 6 as data entry errors (corrected), 5 as clinically implausible values (queried with site), and 3 as extreme but valid values (retained). Five variables exhibited severe right skew (skewness >1.5) and were log-transformed for outlier detection and subsequent parametric tests. Heuristic quality scores ranged from B to A across variables."

### In Limitations

**Example**:
> "Data quality assessment used heuristic screening tools with arbitrary thresholds (e.g., |z|>3 for outliers); these are not validated quality metrics. Manual review of flagged values was performed to mitigate false positives. Missing data were assumed to be missing at random; this assumption cannot be verified from the observed data, and residual bias cannot be excluded."

---

## Advanced Topics

### When to Use Each Outlier Transformation

| Data Characteristic | Recommended Transform | Rationale |
|---------------------|----------------------|-----------|
| Right-skewed biomarker (e.g., CRP, PSA) | Log | Multiplicative process, often log-normal |
| Count data with overdispersion | Square root | Variance-stabilizing for Poisson-ish data |
| Bounded continuous (e.g., %) | None | Check lower and upper bounds directly. Logit is unavailable in this screen. |
| Symmetric with heavy tails | None | Use MAD-based detection instead |
| Bimodal distribution | None | Outlier detection may misidentify modes |

### The MCAR Testability Explanation (if enabled)

`checkdata` does not run Little's MCAR test: the test compares means across
missingness patterns using the other variables in the dataset, so it cannot be
computed from one variable. With **MCAR testability explanation** enabled, the
Quality Assessment Summary (and the Data Patterns table, when shown) states this
limitation.

- The runs and dropout results describe where the missing values sit along the row order; they are not tests of the missingness mechanism
- For Little's MCAR test on numeric variables, use **Multi-Variable Visual Quality** (`dataquality`) with missing value analysis enabled
- Choose 2–53 varying numeric measurements in advance. **Test N** counts rows with at least one observed eligible measurement. The missingness summary includes all rows.
- Among the test rows, more than 31 incomplete measurements or a row missing all 31 incomplete measurements prevents the calculation. A non-significant result cannot establish MCAR.

### Quality Score Weights

Current penalty weights are fixed:

- Missing: 40 pts max
- Outliers: 30 pts max
- Variability: 25 pts max
- Clinical: 20 pts max
- Sample size: 30 pts max

**For custom weighting**, users can:

1. Review component breakdown in output
2. Manually compute weighted score with their priorities
3. Example: If missingness is critical, weight it 50 pts instead

---

## Troubleshooting

### Issue: All outliers flagged by Z-score only, none by IQR/MAD

Inspect the distribution, ties and units. The methods use different scales.
Check whether the MAD and IQR rules were available and whether a transformed
scale is appropriate before repeating the screen. Report any transformation.

### Issue: CV suppression message even though I want to see it

**Likely cause**: Mean is near zero (by design to avoid unstable ratios)

**Solution**:

1. Verify that the mean is sufficiently far from zero in the recorded units
2. Check if CV is meaningful for your data:
   - ✅ Meaningful: Ratio-scale data (weight, concentration, time)
   - ❌ Misleading: Interval scale (temperature in °C), difference scores
3. Use absolute spread such as MAD or IQR when the denominator is unstable

### Issue: Clinical checks flag many correct values

**Likely cause**: Population or unit mismatch

**Solution**:

1. Check the unit stated in the message ("assumed kg", "assumed cm", ...); it is inferred from the variable name or the median
2. Disable checks for specialized populations (pediatric, ICU, etc.) or when the assumed unit is wrong
3. Manually review flagged values and document as expected for your cohort

### Issue: Quality grade seems too harsh/lenient

**Likely cause**: Heuristic thresholds don't suit your context

**Solution**:

1. Review **component breakdown** to identify specific penalties
2. Interpret grade in context:
   - Clinical trial: Grade B may be excellent
   - Real-world observational: Grade C may be expected
3. Use component metrics directly instead of letter grade
4. Remember: Grade is screening tool, not validated metric

### Issue: "Informative only" warning for n=9 sample

**Not an issue**: This is by design for n<10

**Explanation**:

- Small samples make outlier detection unreliable
- Single-method flags shown for QC purposes
- Clear warning prevents over-interpretation

**Action**:

- Use informative flags to detect obvious errors
- Manually verify all flagged values
- Do not report as statistically validated outliers
- Collect more data if possible for robust detection

---

## Example Workflow

### Step 1: Initial Screening

**Run the initial check**

- Enable all display options
- Default transformation (None)

**Review**:

- Quality grade for overall impression
- Missing % for each variable
- Outlier counts

### Step 2: Detailed Investigation

**For variables with issues**:

**High missing (>20%)**:

- Check missingness pattern (runs test p-value)
- Check whether missingness in the last quarter of rows reflects actual loss to follow-up
- Plan imputation or sensitivity analysis

**Many outliers**:

- Check skewness
- If skewed, re-run with transformation
- Verify consensus outliers manually

**Clinical check flags**:

- Review in clinical context
- Document expected outliers for population

### Step 3: Data Cleaning

**For each identified issue**:

**Data entry errors** (verified outliers):

- Correct in source data
- Document correction log
- Re-run quality check

**Missing data**:

- Attempt to retrieve from source if possible
- Assess the implications for the planned analysis and document the assumptions
- Plan relevant sensitivity analyses independently of a percentage threshold

**Valid extreme values**:

- Retain in dataset
- Flag for sensitivity analysis
- Document clinical rationale

### Step 4: Final Quality Report

**Prepare summary**:

```
Variable Quality Summary:
- Total variables checked: 25
- Variables with Grade A: 18 (72%)
- Variables with Grade B: 6 (24%)
- Variables with Grade C: 1 (4%)
- Variables excluded (>50% missing): 0

Specific actions taken:
- Corrected 6 data entry errors (outliers verified in source)
- Queried 5 implausible values with data collection site
- Retained 3 extreme but valid values
- Planned multiple imputation for 2 variables (22-28% missing)
- Log-transformed 5 right-skewed variables for analysis
```

### Step 5: Documentation

**For methods section**:

- Summarize quality assessment approach
- Report key quality metrics (% missing, # outliers)
- Describe cleaning procedures performed

**For analysis plan**:

- Note variables requiring transformation
- Specify imputation methods
- Plan sensitivity analyses for quality concerns

**For study files**:

- Save quality check output
- Maintain correction log
- Archive cleaning decisions with rationale

---

## References and Further Reading

### Statistical Methods

1. **Outlier Detection**:
   - Iglewicz, B., & Hoaglin, D. C. (1993). *How to detect and handle outliers*. ASQC Quality Press.
   - Leys, C., et al. (2013). Detecting outliers: Do not use standard deviation around the mean, use absolute deviation around the median. *Journal of Experimental Social Psychology*, 49(4), 764-766.

2. **Missing Data**:
   - Little, R. J. A. (1988). A test of missing completely at random for multivariate data with missing values. *Journal of the American Statistical Association*, 83(404), 1198-1202.
   - Rubin, D. B. (1976). Inference and missing data. *Biometrika*, 63(3), 581-592.

3. **Quality Assessment**:
   - Van den Broeck, J., et al. (2005). Data cleaning: detecting, diagnosing, and editing data abnormalities. *PLoS Medicine*, 2(10), e267.
   - Kang, H. (2013). The prevention and handling of the missing data. *Korean Journal of Anesthesiology*, 64(5), 402-406.

### Reporting Guidelines

- STROBE Statement (observational studies): <https://www.strobe-statement.org/>
- RECORD Guidelines (routinely collected data): <https://www.record-statement.org/>
- CONSORT (clinical trials): <https://www.consort-statement.org/>

### R Packages Used

- Base R: `stats::mad()`, `stats::quantile()`, `stats::phyper()`

---

## Contact and Support

- Change history: see `NEWS.md` of the ClinicoPathDescriptives package
- Issues and feature requests: <https://github.com/sbalci/ClinicoPathJamoviModule/issues> (include example data and screenshots)
- Documentation: <https://www.serdarbalci.com/ClinicoPathDescriptives/>

---

## Appendix: Quick Reference

### Interpretation Thresholds

| Metric | Threshold | Interpretation |
|--------|-----------|----------------|
| Missing % | Above 5, 15, 30 or 50% | Increasing heuristic penalties. See the missingness table for exact bands. |
| Outliers (n>=10) | >=2 methods | Consensus outlier, investigate |
| | 1 method | Not listed in the consensus table |
| Skewness | -0.5 to 0.5 | Approximately symmetric |
| | 0.5 to 1 or -1 to -0.5 | Moderate skew, consider transform |
| | >1 or <-1 | Highly skewed, consider transform or rank-based methods |
| CV | Absolute mean below the configured minimum | Suppressed. Check the measurement scale. |
| Runs test p | <0.05 | Reject randomness (clustered/alternating) |
| | >=0.05 | No clustering or alternation detected |
| Quality Grade | A (90-100) | Excellent (heuristic) |
| | B (80-89) | Good with minor issues |
| | C (70-79) | Quality concerns detected |
| | D (<70) | Significant quality issues |

### Decision Tree

```
Variable Quality Check
│
├─ Numeric variable
│  │
│  ├─ Check skewness
│  │  ├─ >1 → Inspect the right tail and decide whether a transformation is meaningful
│  │  └─ <=1 → Use raw data
│  │
│  ├─ Run outlier detection
│  │  ├─ n>=10 → Consensus when two or more methods are usable
│  │  ├─ 4<=n<10 → Informative only (single method OK, verify manually)
│  │  └─ n<4 → Insufficient data
│  │
│  ├─ Check missing %
│  │  ├─ Any missing → Check patterns and document reasons
│  │  └─ Evaluate how the gaps affect the intended analysis
│  │
│  └─ Check CV
│     ├─ Shown → Interpret relative variability
│     └─ Suppressed → Use MAD or IQR
│
└─ Categorical variable
   │
   ├─ Check entropy balance
   │  ├─ >0.8 → Well balanced
   │  └─ <=0.6 → Imbalanced, check if OK
   │
   └─ Check rare categories
      ├─ Any <threshold% → Check expected cell counts
      └─ All >=threshold% → Still verify test assumptions and expected counts
```

---

## Changelog

The 1.2.0 guide clarifies clinical unit assumptions, missingness checks,
transformations and the limits of the heuristic grade.

*For questions or issues with this module, please refer to the GitHub repository or contact the package maintainer.*
