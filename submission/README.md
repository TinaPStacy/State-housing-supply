# State Housing Navigator | Challenge submission

Christina Stacy, PhD (founder, EquiCity Research), and Brian Stacy, PhD
(independent project co-creator).

## Deliverables

| Required item | File or link |
| --- | --- |
| Live interactive tool | [State Housing Navigator](https://tinapstacy.github.io/State-housing-supply/) |
| Slide deck (12 slides) | [PDF](State_Housing_Navigator_Pitch.pdf), [editable PowerPoint](State_Housing_Navigator_Pitch.pptx) |
| Demonstration video (3:53) | [MP4](State_Housing_Navigator_Demo.mp4), [optional SRT captions](State_Housing_Navigator_Captions.srt) |
| Model and assumptions (2 pages) | [PDF](Model_and_Assumptions_Overview.pdf), [Word](Model_and_Assumptions_Overview.docx) |
| Policy scenario comparison (1 page) | [PDF](Policy_Scenario_Comparison.pdf), [Word](Policy_Scenario_Comparison.docx) |
| Source code | [Repository README](../README.md), [MIT license](../LICENSE), [model and app code](../code/) |
| Dependency inventories | [Official GitHub SPDX SBOM](github_sbom.spdx.json), [npm CycloneDX SBOM](npm_sbom.cyclonedx.json), [R dependency inventory](r_dependency_inventory.csv), [GitHub Actions license inventory](github_actions_license_inventory.csv) |

The slide deck uses the published national central estimates. The PDF is the required deck
submission; editable files are included for convenience.

## Disclosures and outstanding verification

- AI tools, including OpenAI Codex, assisted with code, literature screening,
  documentation, website development, and presentation/video editing.
- A local speech recognition model was used to locate cuts and produce the
  optional subtitle file. Its weights are not part of this submission or
  necessary to operate the Navigator. Narration is Christina's own voice.
- The live tool uses public Census data, documented research references and
  GeoJS for approximate visitor state selection. See [methods](https://tinapstacy.github.io/State-housing-supply/methods/)
  and the [source and existing-law documentation](../data/).
- The first-party source code is MIT licensed. Third-party photos and data
  retain their original rights; see [photo credits](../data/photo_credits.csv).
- The official GitHub SPDX 2.3 SBOM was exported December 21, 2026.
  It contains 138 package records, including the repository itself. Its
  eight unlicensed action records are supplemented by the upstream
  workflow license inventory. `r-lib/actions@v2` declares CC0-1.0;
  its eligibility under the challenge rule needs clarification.
  Security settings and unresolved alerts require owner verification.
- On December 21, GitHub reported successful CodeQL and Pages runs for
  commit `99c6341`; offline tests also passed for that commit. CodeQL does not
  cover R in this repository. Passing workflows do not establish zero alerts.
- R and certain R packages have copyleft licenses. The live static website
  does not require R, but the reproducible analytical pipeline does. The
  supplementary R inventory records licenses from matching installed
  DESCRIPTION files for all 51 locked packages, including GPL, LGPL and
  MPL licenses. The competition's dependency eligibility rule requires resolution or written
  organizer clarification; no exemption or compliance claim is made.
- Model estimates are conditional, not forecasts. The existing-law review
  is incomplete, and estimates for some partial reforms are unadjusted.

## Submission portal

The organizer's email extended the deadline to December 21, 2026, at
11:59 p.m. ET. The team lead should review the files, ensure the video link
works without an account, enter the final repository commit reference and
submit using [HackHQ](https://hackhq.io/events/c5Z5RfPFh7/submit).
