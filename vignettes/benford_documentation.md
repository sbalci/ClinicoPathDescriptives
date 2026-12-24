# Benford Analysis Documentation

This note summarizes **Benford Analysis** (`benford`): what it does, its options with their jamovi labels and defaults, and the results it produces. Option and result names are the ones used when calling `benford()` from R.

**Menu:** Exploration > ClinicoPath Data Quality > Benford Analysis

## Feature Summary

Compares the leading digits of a positive numeric variable against Benford's Law, using a chi-square goodness-of-fit test, the Mantissa Arc Test and Nigrini's MAD conformity classification. The assessment requires a span of at least two orders of magnitude, at least 100 observations and an expected count of at least one in every digit bin. With sparse bins the approximate chi-square p-value is descriptive only. MAD labels inform the assessment only when their cut-offs exceed sampling noise. A departure does not identify a cause.

A departure is a screening signal and is not evidence of fraud. The analysis stops when the variable contains zeros or negative values or has fewer than 30 valid observations. Leading-digit statistics are computed directly in the module; `benford.analysis` is used only to draw the diagnostic plot.

Dataset weights are not applied; each row counts once.

Open `benford_test.omv` and compare `population_size` with one digit
(500 observations, 9 bins) against `psa_level` with two digits
(460 observations, 90 bins). Change just the digit count on one column
to see the effect of finer bins. The summary covers every bin. The
distribution table shows all nine first digits or the ten largest absolute
departures for two or three digits. The membership table lists up to 100 rows
from the two most-deviating bins, numbered within the filtered data.

Check recorded precision, independence and expected counts. An assigned
identifier can pass the numerical checks while being unsuitable. The span
calculation can set isolated values aside. A 100-fold span meets the
range requirement. For example, 0.07–7 and 7–700 each span two decades.
A span of 0.07–6.99 falls below the threshold.

An unusable selection stops the analysis and clears any previous results.
Remove the selection to return to the instructions. In a locale with a
decimal comma, the detailed range uses a space to separate thousands.

See the [Benford guide](04-benford-comprehensive.Rmd) for examples.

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

## Changelog

The 1.2.0 guide clarifies the saved digit counts, bin displays and range check.
