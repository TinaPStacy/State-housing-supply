# State Housing Supply

## Overview

A project for the [Housing Data and Technology Innovation Challenge](https://housingchallenge.turnout.rocks/),
administered by The Turnout and sponsored by Arnold Ventures.

Build a transparent, replicable, and explainable tool to estimate how state
housing reforms affect housing supply relative to a baseline, for use by
non-technical policymakers. The challenge calls for a baseline and at least
three benchmark reform scenarios.

See [project_details.txt](project_details.txt) for the supplied challenge brief.

This repository contains a skeleton. The state, datasets, methodology, and
scenarios remain to be selected. R is preferred. The planned workflow is API
retrieval, data preparation, analysis, and generation of reproducible results.

## Data Availability

No datasets have been selected, downloaded, or committed. There are currently
no public, partially public, or private datasets in the repository.

Pull data through APIs using extraction code saved in `code/`. Save raw and
prepared data as CSV in `data/`, keeping them separate. Do not use Excel for
storage or data that others cannot access and verify.

For each dataset added, document:

- Availability category (public, partially public, or private).
- Exact source filename and local CSV filename.
- Source name, URL, API endpoint, and access year/date.
- Variable names if only a subset was downloaded.
- License, where applicable, and a statement certifying legitimate access and
  redistribution permission. Verify these rights before certifying them.
- Extraction script, retrieval steps, and relevant version information.

Prefer World Bank data via `wbstats` when relevant and ILOSTAT for labor market
data. Housing sources will be chosen based on project needs.

## Instructions for Replicators

No executable analysis or main script exists yet. No paths need updating and
there are no installation requirements for this empty skeleton.

The intended workflow, to be replaced with exact commands as code is added, is:

1. Clone or download this repository and work from its root directory.
2. Install the R version and packages listed under Requirements.
3. Run the documented API extraction scripts to save raw CSV data in `data/`.
4. Run preparation and analysis through a documented main script in `code/`.
5. Find generated CSV tables, figures, and reports in `output/`.

Use paths relative to the repository root. Record package versions and random
seeds when relevant to reproducibility.

## List of Exhibits

No manuscript tables or figures exist yet. Add a row for each exhibit when
created, including the producing script's line number.

| Exhibit name | Output filename | Script | Note |
| --- | --- | --- | --- |
| None yet | Not applicable | Not applicable | No results generated |

## Requirements

| Requirement | Current status |
| --- | --- |
| Operating system | Skeleton created on Windows; analysis compatibility untested |
| Software and versions | R preferred; required version not selected |
| Packages/libraries | None required yet; record versions as introduced |
| Memory | Analysis requirement not measured |
| Runtime | No analysis exists; runtime not measured |
| Storage | No data or results; analysis requirement not measured |

## Code Description

`code/` contains only a `.empty` placeholder. No extraction, cleaning,
analysis, or main script exists yet. Document each script's purpose, inputs,
outputs, and execution order as it is added.

## Folder Structure

```text
State-housing-supply/
|-- data/        # Raw and prepared CSV datasets
|-- code/        # API extraction, preparation, analysis, and application code
|-- output/      # Generated CSV tables, figures, and reports
|-- project_details.txt  # Challenge details supplied by the project owner
|-- README.md    # Overview, reproduction instructions, and task history
|-- AGENTS.md    # Tina's instructions and assistant workflow
`-- .gitignore  # Local files excluded from version control
```

Each folder contains `.empty` so Git can track it before files are added.
Add subfolders for raw/cleaned data and tables/figures as needed.

## Documentation Workflow

Update this README after every completed task, including documentation and
maintenance. Keep status, data sources, dependencies, script descriptions,
exhibits, and reproduction steps current. Append a dated task-history entry
with changes, validation, limitations, and pending decisions. This instruction
is also saved in `AGENTS.md` for future assistant work.

## Project Status

- Local Git repository initialized on `main`; skeleton verified.
- No datasets, executable analysis, or exhibits exist yet.
- R is preferred; versions, packages, state, and scenarios remain pending.
- License remains to be selected before publishing code, using the challenge's
  permitted licenses.
- Private GitHub repository: [TinaPStacy/State-housing-supply](https://github.com/TinaPStacy/State-housing-supply).
- Project skeleton uploaded through the connected GitHub account.
- Local `origin` points to the private repository. Command-line push requires
  GitHub authentication for this account. Local and remote initial commits
  have separate histories; use a fresh clone for ongoing Git-based work.

## References

- [Challenge website](https://housingchallenge.turnout.rocks/)
- [Participant handbook](https://housingchallenge.turnout.rocks/handbook.html)
- [Official rules](https://housingchallenge.turnout.rocks/rules.html)
- [World Bank reproducible research guidance](https://worldbank.github.io/wb-reproducible-research-repository/guidance_note_wb.html)

## Task History

### 2026-10-04: Repository setup

Created `data/`, `code/`, and `output/` with Git placeholders, this README,
ignore rules, and `AGENTS.md`. Initialized the local Git repository on `main`.
Verified the expected files exist and placeholders are not ignored.
No executable code or tests exist yet.

### 2026-10-04: Reproducibility instructions

Saved Tina's coding, writing, plotting, data, and documentation instructions in
`AGENTS.md`. Added the required reproducibility sections, R preference, CSV
storage rules, and API workflow to this README. Reviewed the linked World Bank
guidance and verified the required sections. Data sources and software
requirements remain pending until analysis begins.

### 2026-10-04: Folder placeholders and GitHub preparation

Replaced folder placeholders with blank `.empty` files in `data/`, `code/`,
and `output/`. Verified that each file is zero bytes. Uploaded the skeleton
to the existing private GitHub repository.

### 2026-10-04: Challenge brief

Saved the supplied challenge details in `project_details.txt` and linked the
file here. The text includes the project purpose, modeling expectations,
and submission deliverables. Verified that the file contains the supplied text.

### 2026-10-04: Private GitHub repository

Kept `TinaPStacy/State-housing-supply` private as requested and uploaded the
seven skeleton files through the connected GitHub account. Linked local
`origin` to that repository. Verified repository visibility and uploaded files.
Command-line push authentication still needs configuration for this account.
Local and remote initial commits have separate histories; clone the GitHub
repository for ongoing Git-based work.
