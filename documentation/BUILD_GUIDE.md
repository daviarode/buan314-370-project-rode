# Build guide: what was done, and how to rebuild it

Written 2026-12-09 for the student. It covers how every file in the repository was made, how each step was checked, and how to regenerate everything from scratch. This is a working guide; the final README (course Part 9) will reuse it.

---

## 1. How to rebuild everything (5 steps)

You need **R 4.6.1** installed. Nothing else needs to be set up first.

1. **Get the project.** Download or clone https://github.com/daviarode/buan314-370-project-rode and open the folder.
2. **Open R in that folder.** In RStudio, open the folder as a project; in a terminal, `cd` into it and type `R`.
3. **Install the exact package versions.** Run `renv::restore()` and answer `y`. It reads `renv.lock`, which records R 4.6.1 and 134 packages, and installs those exact versions.
4. **Run everything.** Run `source("run_all.R")`, or `Rscript run_all.R` from a terminal. It runs every numbered script in order from a clean session and prints each one as it finishes, in about 12 seconds. The raw CDC files are already in `data/raw/`. If they were missing, `01_download.R` would download them and check their fingerprints.
5. **Look at the results:**
   - `data/processed/`: the cleaned data.
   - `output/tables/`: every number.
   - `output/figures/`: every chart, in PNG and PDF.
   - `documentation/`: the logs and results.

Nothing is done by hand. Every file in `data/processed/` and `output/`, and most files in `documentation/`, is rewritten by the scripts. The exceptions are your own decisions (`proposal.md`, the plans and `figure_titles.csv`) and the prompt log.

---

## 2. What each script does (run order)

| # | Script | What it does | Reads | Writes | Packages |
|---|---|---|---|---|---|
| 0 | `00_style.R` | Shared chart theme and one fixed, colorblind-checked color per category. Loaded by the figure scripts, not run alone. | none | `docs/colors.json`, `output/figures/fig00_palette.*` | tidyverse, farver, jsonlite, ragg, here |
| 1 | `01_download.R` | Downloads the 7 CDC NHANES files and their description pages, then fingerprints each one (SHA-256) so anyone can prove they have the same file | CDC website | `data/raw/*.xpt`, `*.htm`, `documentation/raw_checksums.csv`, `documentation/data_provenance.md` (file facts) | haven, digest, here |
| 2 | `01b_inspect_and_screen.R` | Read-only first look at the raw data, plus the first correlation screen | `data/raw` | `documentation/data_inspection.md`, `correlation_screen.md` | haven, dplyr, tidyr, here |
| 3 | `02_audit.R` | Profiles every raw column: missing shares, odd codes, ranges | `data/raw` | `documentation/data_audit.md` | haven, dplyr, here |
| 4 | `03_clean.R` | Applies your 19 approved cleaning steps, and stops if any step affects a different number of rows than the plan predicted | `data/raw` | `data/processed/nhanes_diabetes_adults.csv/.rds`, `documentation/wrangling_log.md` | haven, dplyr, readr, here |
| 5 | `03b_codebook.R` | Writes the dictionary of all 21 columns, using CDC's own definitions | processed data, CDC `.htm` pages | `documentation/codebook.md` | here |
| 6 | `04_validate.R` | Runs 43 automatic checks that the cleaning did what the plan said. It changes nothing. | raw and processed data | `documentation/validation_report.md` | haven, dplyr, here |
| 7 | `05_eda_tables.R` | One summary table per exploration sub-question, with counts beside every percentage and groups under 30 flagged. Also the weighted-vs-unweighted check, the correlation matrix and the heat map. | processed data | `output/tables/eda*.csv`, `documentation/eda_results.md`, `output/figures/fig_corr_heatmap.*` | tidyverse, readr, here |
| 8 | `06_figures.R` | The other 7 report figures. Titles are read from `documentation/figure_titles.csv`, so edits you make there flow into the charts. | processed data, `figure_titles.csv` | `output/figures/fig01…fig10.*` | tidyverse, here |
| 9 | `07_models.R` | The two models: an ordinary regression for HbA1c and a linear probability model for diagnosed. Also fit measures, the classification table, scenarios, a hand check and 3 check plots. | processed data | `output/tables/model*`, `output/figures/fig_m*`, `documentation/model_results.md` | dplyr, tidyr, ggplot2, scales, readr, tibble, here |
| 10 | `08_report_assets.R` | Every number, table and text file in the PDF report. It copies your words from the draft without changing them, and prints how many writing slots are filled and the executive summary's word count. | `output/tables/`, processed data, codebook, wrangling log, `report/draft/report_draft.md` | `report/static/` | dplyr, readr, here |
| 11 | `09_export_html_data.R` | Puts the data and your words into the web page and the README. | `output/tables/`, processed data, `report/draft/report_draft.md` | `docs/index.html`, `output/page_data.json`, `output/tables/explorer_check.csv`, `README.md` | dplyr, readr, jsonlite, here |
| – | `00_draft.R` | Loaded by 08 and 09. Finds the lines in the draft that are not in the blank template. | draft, `scripts/templates/`, proposal | nothing | here |

Package versions are recorded in `renv.lock`. To reinstall them, run `renv::restore()`, as in step 3 above.

---

## 3. What was done, in order

Each step lists its course part, what was made, your decision, and how it was checked.

**Setup (Parts 0 and 3)**
- **Made:**
  - Checked the computer: R, LaTeX (TinyTeX) and GitHub's command-line tool.
  - Created the course folder layout and `CLAUDE.md`, the rules the assistant follows.
  - Created `run_all.R` and set up `renv` to record package versions.
  - Created the public GitHub repository.
- **Your decisions:** the repository name, and committing the raw data files.
- **Checks:** before every push, a scan for personal information, passwords and files over 50 MB. After every push, confirmed GitHub matches the local copy.

**Course intake**
- Read Canvas through Chrome while you were signed in. Saved the instructions, syllabus and announcements to `context/`, which is private and never pushed.

**Problem statements (Part 1)**
- **Yours:** the topic, the decision-maker (a county public health director), and the three statements. Kept as written, after the instructor's change in class.
- **The assistant's part:** a fact sheet (`statement_factsheet.md`) and a list of problems only (`statement_critique.md`). No rewriting.

**Data (Part 2)**
- **Made:**
  - Found NHANES August 2021 – August 2023 at CDC.
  - Downloaded 7 files: demographics, diabetes questions, HbA1c, body measures, insurance, health care use, and medical conditions. The last one is not used in the analysis.
  - Wrote the provenance record and the scorecard, which recommended GO with 2 concerns.
- **Your decision:** GO.
- **Checks:**
  - Every CDC claim in the provenance record is quoted from a CDC page.
  - Anything not found there is marked UNVERIFIED: the license and the citation wording.

**Provenance and audit (Part 4)**
- **Made:**
  - Scripted the download with SHA-256 fingerprints.
  - Joined the files one-to-one on the person ID (SEQN). The join was checked: no row lost or duplicated.
  - Audited every column.

**Cleaning (Part 5)**
- **Plan:** a 19-step cleaning plan. Each step offered the option of keeping the row with the value marked missing.
- **Your decisions:**
  - Approved all 19 steps.
  - Borderline counts as not diagnosed.
  - Missing income becomes its own "Not reported" group.
  - "More than one usual place" counts as yes.
  - "Refused" answers are set to missing, keeping the rows.
- **Result:** 11,933 people → 7,809 adults aged 20+ → **5,767** adults with an HbA1c result.
- **Checks:**
  - The script stops if any count differs from the plan. It stopped once (step 9, insurance answers), and you decided the fix.
  - 43 of 43 validation checks pass.
  - The main counts were re-checked independently.

**Exploration (Part 6)**
- **Plan:** 14 sub-questions plus a weighted-vs-unweighted check (`eda_plan.md`).
- **Made:**
  - 26 tables, with counts beside every percentage and groups under 30 flagged.
  - The correlation matrix and heat map.
  - The comparison with the first correlation screen: no pair changed by more than 0.05.
- **Checks:** key numbers recomputed independently (income bands, race groups, the weighted overall share, uninsured blood-sugar control).
- **Still yours:** the "What I expect" and "What I found" columns.

**Figures (Part 7)**
- **Made:**
  - One shared style and palette. Colorblind safety was checked by simulating the two most common forms.
  - 7 figures plus the heat map: 8 figures in 7 chart forms, 4 of them showing 3 or more variables.
  - Each image was reviewed against the course's chart rules (`figure_review.md`).
- **Your decisions:** approved the set, the titles and the heat map restyle.
- **Checks:** the heat map's overlapping labels were spotted and fixed.

**Models (Part 8)**
- **Your decisions, before anything was fitted:**
  - Predictors: age, BMI, income band and race/ethnicity, the same set in both models.
  - Expected directions: all four go up.
  - Comparison groups: the highest income band and Non-Hispanic White.
  - The three example people.
- **Fitted:** 5,686 rows; the 81 people without a BMI are left out.
- **Checks:**
  - Both models were refit independently, with identical results.
  - Three predictions worked out by hand match R to 8 decimals.
  - All 9 expected directions match.

**Parallel work**
- The figures and the models were built at the same time by two Sonnet assistants, in separate copies of the project, so they could not overwrite each other.
- The lead assistant (Opus) merged both, reran everything and checked the results.
- The separate copies were then removed with your OK.

Every request and who did the work is in `documentation/prompt_log.md`.

---

## 4. What is left

| Item | Who |
|---|---|
| "What I expect" and "What I found" in `eda_plan.md` | You |
| Report text, using `report/draft/report_draft.md` | You |
| Reviewer critique of the figures and models | Assistant (Sonnet), problems listed for you |
| `08_report_assets.R`: every report number written to `numbers.tex` and `.tex` tables, so no number is typed by hand | Assistant |
| LaTeX typesetting of your draft, the number audit, the Overleaf zip | Assistant. You check it compiles in Overleaf. |
| `09_export_html_data.R` and `docs/index.html`, the interactive page, on GitHub Pages | Assistant. You approve turning on Pages. |
| README with the script table (this guide), plus the fresh-copy test | Assistant |
| Slides, the recorded 18–22 minute talk, the postmortem | You. The assistant can supply a fact sheet of evidence for the postmortem. |
| Submission on Canvas | You |

**Open items:**
- Your full name, for the README and the title page.
- The email to Dr. Levkoff: the due time and where to submit.
- Your Overleaf account.
