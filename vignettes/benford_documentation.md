# Benford Analysis Documentation

This note summarizes **Benford Analysis** (`benford`): what it does, its options with their jamovi labels and defaults, and the results it produces. Option and result names are the ones used when calling `benford()` from R.

**Menu:** Exploration > ClinicoPath Data Quality > Benford Analysis

## Feature Summary

Compares the leading digits of a positive numeric variable against Benford's Law, using a chi-square goodness-of-fit test, the Mantissa Arc Test and Nigrini's MAD conformity classification. The assessment requires a span of at least two orders of magnitude, at least 100 observations and an expected count of at least one in every digit bin. With sparse bins the approximate chi-square p-value is descriptive only. MAD labels inform the assessment only when their cut-offs exceed sampling noise. A departure does not identify a cause.

A departure is a screening signal and is not evidence of fraud. The analysis stops when the variable contains zeros or negative values or has fewer than 30 valid observations. Leading-digit statistics are computed directly in the module; `benford.analysis` is used only to draw the diagnostic plot.

Dataset weights are not applied; each row counts once.

## Options

| Option (`.a.yaml`) | UI label | Type | Default | Allowed values |
| :--- | :--- | :--- | :--- | :--- |
| `var` | Variable | Variable | - | permitted: numeric |
| `digits` | Number of digits | Integer | `2` | 1 to 3 |

## Results

| Result (`.r.yaml`) | Title | Type | Shown when |
| :--- | :--- | :--- | :--- |
| `welcome` | Getting Started | Html | Set by the analysis at run time |
| `explanation` | About Benford's Law in Clinical Data | Html | Always |
| `summary` | Analysis Summary | Table | Always |
| `todo` | Guidelines | Html | Always |
| `text` | Detailed Analysis Results | Preformatted | Always |
| `digitDistribution` | Leading-Digit Distribution | Table | Always |
| `text2` | Leading-Digit Bin Membership | Preformatted | Always |
| `binMembership` | Observations in the Two Selected Bins | Table | Always |
| `reportSentence` | Clinical Report | Html | Always |
| `plot` | Digit Distribution Analysis | Image | Always |

"Shown when" gives the jamovi visibility rule: an option name means that option is switched on, and `option:value` means the option is set to that value.

Errors, warnings, and notes are shown as notices at the top of the results.
