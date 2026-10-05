# Baseline validation decision, October 5, 2026

The four current baseline candidates can support research sensitivity
analysis. None is approved for a public policy counterfactual or a
statistical uncertainty interval.

Archived PEP vintages 2014-2018 now provide historical tests. Each forecast
trains only on its original vintage. Outcomes use revised 2010-2019
intercensal data. July 1 dates are retained. The error decomposition is:

level error = origin revision + growth error.

This separates revised starting levels from missed growth. Growth errors
can still reflect revisions to historical growth rates.

Mean absolute growth error as a percentage of target housing stock,
averaged equally across state-origin observations:

| Model | Three years | Five years |
|---|---:|---:|
| No change | 2.223% | 3.656% |
| Drift | 1.049% | 1.849% |
| Recent trend | 0.959% | 1.873% |
| Damped trend | 1.152% | 2.259% |

These are forecast errors, not policy effects or confidence interval widths.
Each state contributes three forecast dates at three years and one at
five years. Recent trend performs best at three years; drift's five-year
advantage is small. Pennsylvania shows the same numerical ordering. These horizons mostly use vintages before a Census method change.
They must not guide model choice. No final model is selected.

## Limits and next work

- Vintages are published after their reference year. Release dates are not
  modeled, so this is vintage-conditioned validation, not fully real-time
  forecasting. A one-year target may be near the origin's release date.
- These forecast origins predate the pandemic. They cannot alone
  calibrate uncertainty for forecasts from 2025.
- State errors share economic shocks. They are not independent draws for
  aggregating uncertainty or independent time replications.
- Evaluate longer histories with explicit decennial boundary handling and
  preserve evaluation data outside model selection.
- Establish exposure, implementation dates, delivery lags, and transferable
  effects before releasing reform projections.

Tests verify that future outcomes cannot change predictions and that
revisions are decomposed correctly. Input checksums are verified. State
totals in national tables reconcile exactly to U.S. totals. The website
exposes no new forecasts or reform coefficients.

Reproduce with `Rscript code/run_estimation.R` from the repository root.

## Review correction

The archived tests are revision diagnostics. Signed bias and the share of
positive growth errors must accompany absolute errors. A typical error as
a share of growth is not a calibrated plus/minus uncertainty interval.
The 2022 Pennsylvania stock increase remains unresolved. Do not attribute
it to a reform or use it to calibrate take-up.
