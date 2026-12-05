# Project review, October 25, 2026

## Assessment

The repository is a research prototype, not a submission-ready reform tool.
It provides state housing history, evidence summaries, an exploratory reform
simulator, and provisional historical housing-gap benchmarks. The central
remaining task is a defensible baseline plus three state reform scenarios.
Passing arithmetic tests does not validate the policy assumptions.

Requirements were checked against AGENTS.md, project_details.txt,
output/project_specification.md, and the earlier REVIEW.md. The official
rules URL could not be retrieved in this review. Current external deadlines,
handbook scenario specifications, and licensing rules remain unverified.
Earlier review quotations should not be treated as current certification.

## Requirements and scope

| Requirement | Current assessment |
| --- | --- |
| Transparent state reform tool versus baseline | Interface and arithmetic exist; validated baseline and state effects pending |
| At least three of five benchmark scenarios | Three reform families exist; exact handbook compliance remains unverified |
| Pennsylvania pilot | Supported within an all-state selector; focus calibration on Pennsylvania |
| Five-year comparison | Available in exploratory UI; additional ten-year paths are optional scope |
| Explainable assumptions and uncertainty | Assumptions disclosed; calibrated uncertainty and exposure pending |
| Reproducible public data and code | CSV caches, extraction code, lockfiles and tests exist; issues below remain |
| Public repository and working release | Local documentation says private/local; remote state not verified |
| Model overview and scenario comparison | Draft files exist; final consistency and completeness pending |
| Slide deck and five-minute video | No final deliverables identified in reviewed files |
| SBOM | JavaScript SBOM and separate R inventory exist; final format and completeness require review |

Retain history, evidence, and the three reform families. Freeze additional
shortage-method research, peer metrics, narrative redesign, and ten-year
extensions until the five-year Pennsylvania tool is defensible. Existing
shortage estimates can remain clearly labeled context. They are not needed
to estimate incremental housing production and are not a Freddie Mac
replication. Original causal estimation is one possible method, not a
requirement established by project_details.txt. A justified accounting model
may satisfy the methodological objective.

## Code review findings

1. **P1, scientific readiness:** code/R/exploratory_simulation.R:4-15 extends
   2020-2025 stock growth mechanically. Lines 30-37 assign illustrative
   adjustment schedules to equilibrium findings. Exposure and transfer are
   user assumptions. These are disclosed appropriately, but cannot establish
   expected state reform impacts or a no-additional-policy baseline.
   Define exposure, baseline treatment of existing reforms, delivery timing,
   and uncertainty before promoting outputs to submission results.
2. **P2, stale pipeline outputs:** _targets.R:25-35 sources peer and pressure
   scripts by filename without declaring those scripts, their helper code,
   or their income/rent-burden caches as tracked file inputs. Editing those
   files alone need not invalidate the publication targets. Add explicit
   dependencies or source tracked functions and pass tracked data arguments.
   The shortage stage already demonstrates explicit script tracking.
3. **P2, unchecked interpretive inputs:** code/R/shortage_data.R:17-35 reuses
   dictionaries without checksum validation, while raw estimates are checked
   at line 61. Dictionary labels determine age-group aggregation, so altered
   labels can change estimates without a raw-data checksum failure. Archive
   and verify dictionary provenance and hashes and test age-bin membership.
4. **P2, documentation contradicts the product:** the README opening and
   reproduction step 3 described a four-slide, history-only product, while
   the app includes shortage estimates and numerical exploratory scenarios.
   The overview and main instructions were corrected in this review. Older
   dated entries remain historical records. The project specification's
   user journey and full exhibit inventory still need consolidation.

Additional reproducibility deviation: the active stock downloader retrieves
Census XLSX tables over HTTP, then archives CSV. It does not use an API,
contrary to the repository's API-only instruction. It does satisfy CSV
storage. Prefer an equivalent official API if available, or document a
specific exception before calling the workflow fully compliant.

## Validation and repository state

- All nine offline R test scripts passed. R emitted locale warnings.
- All 11 JavaScript tests passed at the start of this review.
- Svelte checking then failed on a missing aria-query module. Production
  build failed resolving d3-dsv. Browser tests failed loading Playwright's
  babelBundle. Installed dependencies are incomplete or changing; no current
  clean build or browser result is certified. Restore from the lockfile and
  rerun checks in a stable environment before release.
- targets::tar_outdated() completed and reported shortage_inputs and
  shortage_publication. The complete pipeline was not rerun and no new data
  were downloaded. A clean-checkout reproduction was not performed.
- Last local commit: edb5e27, October 6. Many tracked edits and untracked
  scripts, data and outputs exist. The newest prototype is not represented
  by that commit. Preserve and review these files before making a checkpoint.
- CI, Dependabot and CodeQL configuration files exist. Remote execution,
  repository visibility, security alerts and submission registration were
  not verified.

## Next work, in order

1. Confirm the current handbook's three scenario definitions and five-year
   timing convention, plus submission and licensing requirements.
2. Stabilize the installed dependencies, fix pipeline tracking and dictionary
   integrity, then reproduce and checkpoint the current prototype.
3. Complete a documented Pennsylvania baseline and three policy assumptions
   with defensible exposure, net additions, timing and sensitivity ranges.
4. Obtain independent analytical review, then align methods, comparison,
   SBOM, deck and demo with the final outputs. Keep publication gates closed
   until that review is complete.
