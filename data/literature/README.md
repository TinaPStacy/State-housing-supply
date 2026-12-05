# Housing supply literature and parameter evidence

Reviewed October 25, 2026. The publication window is October 25, 2016,
through October 25, 2026, including verified online-first articles.

Start with [the evidence JSON](evidence_review.json). It contains 27 studies,
40 selected evidence records, findings, identification methods, uncertainty,
source locators, policy relevance, and nine parameter requirements.
There are 25 journal articles, one published economics handbook chapter,
and one separately classified Urban Institute research report.

This is a targeted review, not an exhaustive systematic review or a
meta-analysis. It prioritizes the project's Pennsylvania five-year scenarios:
missing middle, transit density, and parking reform. Published economics
research is supplemented by directly relevant planning research.

## What was read

Methods, results and limitations were reviewed for 20 empirical or qualitative
studies. Relevant sections were reviewed for three literature syntheses.
Two studies received abstract-only screening (San Jose and Minneapolis),
and two received partial-text screening (Seattle parking and the recent
Supply Skepticism review). These access limits are recorded in the JSON.
The limited-text records cannot supply calibrated parameters.

Eighteen public PDFs are saved locally in `reading_copies/`, alongside
page-marked text extractions. Additional texts were read through public
publisher or author-uploaded pages. A successful download does not establish
that it is the final version. The JSON identifies the version actually read.
Several working versions need final-table reconciliation before calibration.

Reading copies are ignored by Git. Public access does not automatically
grant permission to redistribute an article in a public repository. Original
summaries, bibliographic facts and source links are retained in tracked files.
The code does not bypass access restrictions. No paper's license is replaced
by the repository's MIT license.

## Files and provenance

| File | Contents |
| --- | --- |
| `evidence_review.json` | Authoritative curated review and parameter mapping |
| `evidence_to_parameter.csv` | One row per selected evidence record |
| `study_inventory.csv` | One row per study, including text-review limits |
| `source_catalog.csv` | DOI, exact download URL and intended source version |
| `crossref_metadata.csv` | Public Crossref API bibliographic facts and dates |
| `retrieval_manifest.csv` | Retrieval results, timestamps, PDF hashes and pages |
| `search_log.csv` | Search terms and coverage of the main search passes |
| `reading_copies/` | Local PDF and text cache, excluded from Git |

Source filenames are the final path components of download URLs in the
catalog; some sources are API endpoints rather than named files. The manifest
records the resolved URL and stable local PDF name. All sources were accessed
in 2026. API metadata endpoints are recorded per DOI in the metadata CSV.
Crossref license fields are publisher-supplied, version-specific metadata,
not blanket redistribution permission. Article rights remain with their
respective owners. No restricted statistical microdata or credentials are
included. The review does not certify redistribution rights for cached papers.

The JSON was curated from reading, not generated from abstracts by the
retrieval script. No automated procedure can reproduce the research judgments
without rereading the identified versions. Original numerical units are kept;
null values mean unavailable or unextracted, never an assumed zero.

## Reproduction and validation

From the repository root, with Python 3.9 or later and R available, install
the optional PDF dependency once:

```text
python -m pip install -r code/literature/requirements.txt
```

Then retrieve the sources and reproduce the tabular exports:

```text
python code/literature/acquire_sources.py --pdfs
python code/literature/prepare_review.py
Rscript code/literature/export_evidence.R
python code/literature/validate_review.py
```

The acquisition step requires network access, Python's standard library and
`pypdf`. It uses the Crossref REST API for metadata and direct public URLs for
publication documents, which are literature sources rather than statistical
API datasets. Failed article retrievals remain in the manifest. Do not treat
them as successful reads. Public URLs can change or block automated access.
The retrieval script does not replace a cached PDF; delete only the specific
local copy intentionally if a new version is needed, and review any change.

The remaining steps are offline. They need `jsonlite` in R; Python provenance
preparation and validation use only the standard library. Preparation attaches
metadata and checksums without changing curated estimates. R exports the CSVs.
Validation checks identifiers, joins, dates, numerical fields, source locators,
PDF checksums, null preservation, and the absence of selected model parameters.

Validated with R 4.6.0, jsonlite from the project library, Python 3.12.14, and
pypdf 6.10.0 on Windows. Offline export and validation took under 10 seconds
in this session. Acquisition took several minutes, depending on access failures.
No formal peak-memory benchmark was performed. Allow roughly 100 MB for
reading copies (58.3 MB measured in this session). Nothing in
this workflow changes website assets or existing simulation parameters.

## Using the evidence table

Use `effect_id` as a stable row key and `study_id` for citations. Preserve
`evidence_family` to avoid treating multiple Auckland studies as independent
experiments. Keep the source version, outcome, unit, denominator, horizon,
uncertainty, calibration status, and limitations with each estimate.

The JSON's `parameter_requirements` identifies the evidence and remaining
local input needs for each model parameter. The CSV is a starting table,
not an approved coefficient library. All `selected_for_model` values are false.
No estimates were averaged and no low, central or high values were selected.

See [the findings and calibration assessment](../../output/literature/review.md).
