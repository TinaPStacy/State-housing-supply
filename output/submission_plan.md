# Revised submission plan

October 25, 2026. Based on the user-supplied
[Official Rules](../challenge_official_rules.md) and
[Participant Handbook](../challenge_participant_handbook.md).
Official Rules prevail. Live amendments have not been independently checked.

## Scope decisions

Keep the Pennsylvania pilot, existing national context, and three separate
reforms: missing middle, transit density, and parking. Use a transparent
accounting model with justified inputs and sensitivity ranges. Original causal
estimation, parcel-level mapping, and statistical confidence intervals are
not organizer requirements. Parameter validity remains essential.

Freeze additional shortage research, peer metrics, narrative redesign,
ten-year extensions, and new scenarios. Retain existing contextual material
with clear labels. Demonstrate portability through replaceable inputs and
a low-data example after the Pennsylvania model works. Full numerical
calibration for every state is not required by the supplied text.

## Immediate confirmations

- Confirm each participant registered by October 7, 9 a.m. ET, the team has
  1-5 eligible members, and a designated leader. Confirm employer obligations.
  Registration and eligibility cannot be established from repository files.
- Resolve the dependency rule before major new implementation. Rule 7(b)(ii)
  requires permissive dependencies. The R stack includes copyleft components.
  Keep R provisionally while seeking written organizer clarification about
  analysis/build tooling. Disclosure alone is not approval. If the stack is
  not permitted, select a compliant implementation. Removing one dependency
  does not settle the whole-stack question.
- Retain MIT, which is explicitly permitted, with full text and rationale.
  Apache-2.0 is recommended but not mandatory. Review data and image terms
  separately; existing exclusions do not establish every downstream right.
- Disclose AI assistance and third-party components. Only team members may
  assist development; other people may provide guidance (Rules section 5).

No organizer messages, registrations, public releases or submissions are
authorized or performed by this planning update.

## Model completion criteria

| Component | Required work |
| --- | --- |
| Baseline | Current rules and economic conditions, no new policy; document ongoing effects of existing reforms and justify historical trend use |
| Missing middle | 2-6 units, up to three stories, single-family-only eligibility; explicit take-up, replacement losses and delivery lags |
| Transit density | Define major stops, justify proximity and density change, specify parking and statewide exposure |
| Parking | Specify mandate reduction and parking developers still supply; justify feasibility and supply response |
| Common outputs | Annual baseline and separate scenarios, five-year net additions, common timing and economic assumptions |
| Sensitivity | Evidence-backed low/central/high assumptions, null effects where warranted, visible drivers and limitations |
| Validation | Accounting identities, zero exposure/response, demolition, delays, missing inputs and five-year timing tests |

The research-reference examples are not automatically benchmark coefficients.
Explain their applicability and limitations or use a justified mechanism-based
parameterization. Aggregate exposure proxies can be acceptable without parcel
precision. Sensitivity ranges are not statistical confidence intervals.

Resolve timing: current simulation uses start plus horizon, while the methods
draft defines the fifth implementation year as start plus four. Reconcile
July 1 stock with annual flows, and use one documented convention throughout.

## Engineering and release criteria

Restore stable app dependencies and rerun tests, checks, build and browser
tests. Fix targets dependencies for peer/pressure scripts and inputs; verify
shortage dictionary provenance and checksums. Demonstrate a clean checkout
and documented setup with minimal manual steps. Measure runtime and storage.

Rules section 7(d) requires a public GitHub repository, enabled secret scanning
with zero unresolved alerts, enabled Dependabot alerts and CodeQL, and no
unaddressed critical/high findings unless individually justified as allowed.
Verify settings and results, not just workflow files. Document language gaps
in scanning as permitted by the handbook. Do not claim CodeQL covers R.

Export the GitHub dependency-graph SBOM and reconcile coverage with the R
inventory and all components. The existing npm SBOM is not the verified final
export. Consolidate provenance, licenses, API/hosted-service and AI disclosures.
Automate acquisition from authoritative sources and exclude large source
datasets. The project's API-only instruction is stricter than the challenge's
download rule; resolve the current workbook-download deviation explicitly.

Independent analytical review remains a project quality goal, not an organizer
gate. Replace the internal empirical-only release gate with an accounting-model
review checklist only after its criteria are defined and passed. Never relabel
assumption-driven results as causal estimates.

## Deliverables

| Item | Required final form |
| --- | --- |
| Tool | Functional app, notebook or equivalent, not a mockup |
| Source | Public GitHub, approved license, independent documented operation |
| Model and Assumptions Overview | At most 25 single-spaced pages, including purpose, assumptions, data/cleaning, method, limitations, sensitivities and intended users |
| Policy Scenario Comparison | At most 4 single-spaced pages, nontechnical comparison, drivers and limits |
| Deck | PDF, at most 30 slides |
| Demo | At most 5 minutes, viewable without an account |
| SBOM | Exported GitHub SBOM with reconciled dependency coverage |

The team leader submits one complete entry through the team-specific platform
link. Incomplete entries are not scored. Current drafts and a functioning
interface do not satisfy the outstanding analytical and release requirements.

## Proposed schedule

| Dates in 2026 | Completion target |
| --- | --- |
| October 25-31 | Eligibility and dependency clarification, stable installation, benchmark definitions and timing |
| November 1-14 | Pennsylvania baseline and three scenarios with justified inputs and sensitivities |
| November 15-28 | Analytical checks, clean reproduction, low-data portability, common comparison table and review |
| November 29-December 7 | Methods, comparison, provenance, disclosures, security and SBOM |
| December 8-14 | Deck, video, account-free access checks, approved public release and submission rehearsal |
| December 15 | Target submission by leader, with a buffer |
| December 16, 11:59 p.m. ET | Official deadline (Rules section 3) |

Transparency, reproducibility and usability carry 75% of the score together.
Prioritize these alongside defensible parameters over added model complexity.
If selected, the separate finalist demo is January 20, 2027 (15 minutes plus
five minutes of questions). Preparing that presentation is not current scope.
