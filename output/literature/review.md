# Literature findings for parameter development

October 25, 2026. See the [complete JSON](../../data/literature/evidence_review.json)
and [CSV evidence table](../../data/literature/evidence_to_parameter.csv).

The review contains 27 studies and 40 selected evidence records. It includes
25 journal articles, one published economics handbook chapter and one local
research report. Methods, results and limitations were reviewed for 20
studies, with relevant sections reviewed for three syntheses. Two records
are abstract-only and two are partial-text. Eighteen PDFs are cached locally.
This is a targeted review, not an exhaustive systematic review.

## Implications for the three scenarios

| Scenario | Evidence that matters | Parameter implication |
| --- | --- | --- |
| Missing middle | Auckland and Zurich identify supply responses; Portland shows low absolute redevelopment uptake over a long horizon; Seattle documents a production mechanism. | Separate eligible sites, incremental take-up, unit yield and delivery timing. Seattle's descriptive growth rate is not a causal coefficient. |
| Transit density | Sao Paulo has a positive project-filing RD estimate; Boston identifies interacting regulations. Chicago and San Jose caution against assuming immediate delivery. | Specify density intensity, binding rules, demand, complementary requirements and the implementation lag. |
| Parking | Buffalo documents provision below old requirements; nine-city evidence includes heterogeneous effects and nulls. California evidence shows uneven implementation. | Estimate voluntary parking and project feasibility locally. A reduction in spaces does not identify an increase in homes. |

The strongest numerical reform evidence still requires transfer judgments.
For example, Sao Paulo's final linear RD estimate with subprefeitura fixed
effects is 0.00228 additional multifamily building filings per block per
quarter (SE 0.00056). This measures projects, not dwelling units.
[Published article, Table 2B](https://doi.org/10.1257/pol.20230542).

Zurich's supply response emerges mainly after several years, with no
significant living-space increase in the first four years. This supports
caution about early deliveries, without assuming a zero year-five response.
[Published article, Section 5.1](https://doi.org/10.1016/j.jue.2024.103689).

## Corrections to how existing references should be interpreted

The Auckland article's 21,808 additional permits aggregate 2016–2021,
six annual observations around a late-2016 implementation. Its 4.11 percent
normalization uses end-2016 regional housing stock. Neither is an observed
five-year net-stock effect. Historic completion-rate calculations are a
separate step. [Article, Section 5.4](https://doi.org/10.1016/j.jue.2023.103555).

Sao Paulo's final 1.6 percent housing-stock result is an equilibrium
simulation over **2016–2026**, with migration assumptions. The final paper
specifies a ten-year horizon. It is neither an observed five-year effect nor
an undated equilibrium coefficient. Earlier manuscripts report different
headline estimates. [Article, Table 5](https://doi.org/10.1257/pol.20230542).

The 2016 Hagersten parking example predates the exact ten-year window.
It remains an existing project reference but is excluded from this review's
core and is not a causal evaluation. The project's excluded Land-Use Reforms
and Housing Costs paper was not extracted.

Existing application and simulation files were not changed by this task.
Their references still need a separate calibration update using these checks.

## Evidence-to-parameter decisions still needed

The JSON maps evidence to nine requirements: eligible exposure, redevelopment
take-up, net units per redevelopment, delivery lag, permit completion,
voluntary parking, parking feasibility response, regional additionality,
and market-response context. Pennsylvania-specific inputs remain necessary.

No reviewed estimate is selected for the model. Supporting rent, moving-chain
and inferred land-value results cannot be added to physical housing totals.
Multiple Auckland papers represent one policy episode. No pooling, annualizing
of long-run effects, or low/central/high coefficient selection was performed.

Full tables remain inaccessible for San Jose and Minneapolis. Seattle parking
and the recent Supply Skepticism review have only partial-text coverage.
Several accessible versions are working manuscripts of published articles;
their coefficients need final-version reconciliation. Unavailable uncertainty
is recorded as missing rather than invented. Independent extraction review
and replication-code audits remain pending.

## Validation

Offline checks passed for 27 study identifiers and 40 evidence records,
source and parameter joins, date bounds, numerical units and intervals,
CSV agreement, missing-value preservation, and all 18 cached PDF checksums.
All model-selection flags remain false. R CSV export passed under R 4.6.0.
R emitted locale startup warnings but completed successfully. Python 3.12.14
and pypdf 6.10.0 supported acquisition and reading. No analytical pipeline or
website rerun was needed because those inputs and outputs were unchanged.

Retrieval failures are retained in the manifest. API bibliographic metadata
is public; cached article files retain their own rights and are ignored by Git.
