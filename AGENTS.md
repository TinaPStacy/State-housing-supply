# Tina's Instructions

## Background

The project owner is an Urban Institute economist. Write clearly and
professionally for a broad audience, including policymakers and stakeholders.
Keep explanations concise. Avoid fluffy language, em dashes, and filler phrases.
Use parentheses and commas to separate clauses.

## Coding and documents

- Prefer R and follow data science best practices for reproducibility.
- Use meaningful, descriptive names for variables, functions, and objects.
- Use snake_case for variables and functions. Avoid reserved words.
- Save input data and tabular outputs as CSV. Do not use Excel for data storage.
- Use spaces around operators, for example `x <- 10`.
- Indent code with 2 spaces, not tabs. Limit code lines to 80 characters.
- Use blank lines to separate logical sections.
- Give functions clear, concise names describing their purpose.
- Document functions with comments, especially complex logic.
- Pass data as arguments rather than using global variables within functions.
- Explain code blocks and non-obvious logic; avoid restating code in comments.
- Use Roxygen2 style for documenting R functions and packages.
- When creating R packages, follow package conventions, include DESCRIPTION
  metadata, and use namespaces to manage exports and imports.
- In Quarto, organize and label chunks, use Markdown for context, and keep
  documents focused and concise.

## Plotting

- Use `theme_minimal()` in ggplot2 by default. Prioritize clarity and simplicity.
- Use large fonts readable in reports and presentations. Keep plots simple.
- When countries appear, label USA, China, India, Brazil, Egypt, Indonesia,
  Russia, Mexico, Nigeria, and Bangladesh.
- Also label countries with the highest and lowest values.
- Label outliers that are not small-population countries.
- Avoid labeling every country. Do not label extremely small countries because
  of data quality concerns.

## Data

- Prefer World Bank data via `wbstats`; use ILOSTAT for labor market data.
- Always pull data through an API and include extraction code in the repository.
- Save raw data in `data/`, separate from cleaned data.
- All extraction must be reproducible. Do not use data that others cannot
  access and verify.
- Follow the linked reproducible research guidance where relevant:
  https://worldbank.github.io/wb-reproducible-research-repository/guidance_note_wb.html

## README for reproducibility packages

Required sections:

1. **Overview**: concise contents and workflow from start to finish.
2. **Data Availability**: list every dataset as public, partially public, or
   private. Record exact source filename, source name, URL, access year,
   variable names for subsets, license where applicable, and a statement
   certifying legitimate access and redistribution rights. Also record the
   local CSV filename. Verify rights before certifying them.
3. **Instructions for Replicators**: ordered steps, where to place data, paths
   to update, and the main script to run.
4. **List of Exhibits**: map manuscript tables and figures to output filenames
   and producing scripts with line numbers.
5. **Requirements**: OS, software versions, packages, memory, runtime, storage.

Also include **Code Description** and **Folder Structure**. Preserve the
requested lowercase `data/`, `code/`, and `output/` names. Add raw/cleaned data
and main/annex tables/figures subfolders as needed.

Exhibit table template (example files, not existing artifacts):

| Exhibit name | Output filename | Script | Note |
| --- | --- | --- | --- |
| Table 1 | balancetable.csv | 02_analysis.R (line 23) | Main tables |
| Figure 1 | reg_results.png | 02_analysis.R (line 40) | Annex figures |

At the skeleton stage, explicitly identify pending datasets, scripts, and
requirements instead of inventing them.

## Repository workflow

- Update `README.md` after every completed task, including documentation-only and maintenance tasks.
- Keep the README's project status, folder structure, setup, dependencies, and reproduction instructions accurate when they change.
- Append a dated task-history entry summarizing what changed and how it was validated. Record any limitations or unresolved decisions honestly.
- Store datasets in `data/`, implementation and analysis code in `code/`, and generated results in `output/`.
- Document data provenance and methodology assumptions as they are introduced. Do not commit secrets or data that cannot be shared publicly.
