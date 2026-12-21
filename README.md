# Deciding How to Diagnose Diabetes

Diabetes, income and race in NHANES, 2021 to 2023

<!--AUTHOR-->
Author: Davia Rode
<!--/AUTHOR-->
BUAN 314, Dr. Levkoff, University of San Diego, Fall 2026

## Problem statements

- **Descriptive:** For the health director, this compares diagnosis and treatment rates across income, race/ethnicity, and insurance, for adults in the US that are 20 or older. This study is built to give guidance for the health director to see which groups are more likely to be diagnosed with diabetes based on their socioeconomic factors in order to better budget for screenings.
- **Predictive:** We are predicting two things before any lab test: HbA1c and diagnosis. HbA1c is recorded as a number and is the typical factor when deciding whether an individual has diabetes, for adults in the US that are 20 or older. The second prediction is diagnosis, measured in yes or no. We will predict the likelihood of whether or not an individual receives a diagnosis. These things will be predicted based on age, BMI, income, and race/ethnicity and could be used for the health director to predict which groups to help.
- **Prescriptive:** For the director, create new policies and optimize them based on socioeconomic factors to create more access for low-income individuals; scope is adults in the director’s county. The goal is to increase the number of undiagnosed people found and help provide means to get them treated. Reallocation of limited budget to decide where more screening should occur or how to help people get more coverage.

## Links

| What | Where |
|---|---|
| Static report (PDF) | [report/static_report.pdf](report/static_report.pdf), compiled in Overleaf from [report/static/](report/static/) |
| Interactive report | [docs/index.html](docs/index.html); web address: https://daviarode.github.io/buan314-370-project-rode/ _(works once GitHub Pages is switched on)_ |
| Postmortem | [documentation/postmortem.md](documentation/postmortem.md) |
| Prompt log | [documentation/prompt_log.md](documentation/prompt_log.md); instructions passed to helper models: [documentation/delegated_prompts.md](documentation/delegated_prompts.md) |

## Data

- **Source:** CDC National Health and Nutrition Examination Survey (NHANES), August 2021 to August 2023. One row is one person.
- **Files used:** demographics, diabetes questionnaire, glycohemoglobin (HbA1c), body measures, health insurance, and hospital use and access to care. A seventh file (medical conditions) was downloaded and screened but is not in the final data.
- **Terms:** public domain, under the NCHS Data User Agreement. File addresses, dates, checksums and the citation are in [data_provenance.md](documentation/data_provenance.md).
- **How to get it:** the CDC files are included in `data/raw/`. `scripts/01_download.R` downloads any that are missing, straight from CDC, with no account needed.
- **After cleaning:** 5,767 adults aged 20 and older with an HbA1c result, and 21 variables ([codebook](documentation/codebook.md), [wrangling log](documentation/wrangling_log.md)).

## Run it

You need R 4.6.1. Package versions are in `renv.lock`, with a readable copy in [package_versions.txt](documentation/package_versions.txt).

1. Download or clone this repository.
2. Open a terminal in the project folder.
3. Install the recorded packages: `Rscript -e 'install.packages("renv", repos = "https://cloud.r-project.org"); renv::restore(prompt = FALSE)'`
4. Run everything: `Rscript run_all.R`
5. Open `docs/index.html` in a browser. To make the PDF, compile `report/static/main.tex` with pdfLaTeX, for example in Overleaf.

## Folders

| Folder | What is in it |
|---|---|
| `data/raw/` | CDC files exactly as downloaded, never edited |
| `data/processed/` | The cleaned data, written by `03_clean.R` |
| `scripts/` | All R code, numbered in the order it runs |
| `output/` | Tables, figures and the web page's data |
| `documentation/` | Proposal, plans, codebook, logs, checks and postmortem |
| `report/` | The author's draft text and the LaTeX source (`static/`) |
| `docs/` | The interactive report |

## Scripts, in order

`run_all.R` runs these from start to finish. All of them also use the `here` package.

| Script | What it does | Reads | Writes | Packages |
|---|---|---|---|---|
| `00_style.R` | Sets the shared chart style and colors; loaded by later scripts | nothing | `docs/colors.json`, palette figure | tidyverse, jsonlite, farver, ragg |
| `00_draft.R` | Reads the author's text from the draft without changing it; loaded by 08 and 09 | draft, blank template, proposal | nothing | none |
| `00_import_writing.R` | Copies the author's text from their Google Doc into the draft; run by hand, not by `run_all.R` | plain-text export of the Google Doc, blank templates | `report/draft/report_draft.md` | none |
| `01_download.R` | Downloads the CDC files and records checksums | CDC website | `data/raw/`, `data_provenance.md` | haven, digest |
| `01b_inspect_and_screen.R` | Inspects the variables and screens correlations | `data/raw/` | `data_inspection.md`, `correlation_screen.md` | haven, dplyr, tidyr |
| `02_audit.R` | Lists data problems without fixing any | `data/raw/` | `data_audit.md` | haven, dplyr |
| `03_clean.R` | Applies the approved cleaning plan | `data/raw/`, `cleaning_plan.md` | `data/processed/`, `wrangling_log.md` | haven, dplyr, readr |
| `03b_codebook.R` | Writes the codebook | processed data, CDC codebooks | `codebook.md` | none |
| `04_validate.R` | Runs 43 checks and stops if any fails | processed and raw data | `validation_report.md` | haven, dplyr |
| `05_eda_tables.R` | Makes the exploration tables and correlation figure | processed data | `output/tables/`, `output/figures/`, `eda_results.md` | tidyverse |
| `06_figures.R` | Draws the exploration figures | processed data, `figure_titles.csv` | `output/figures/` | tidyverse |
| `07_models.R` | Fits the two linear regressions | processed data, `figure_titles.csv` | `output/tables/`, `output/figures/`, `model_results.md` | tidyverse, scales |
| `08_report_assets.R` | Writes the PDF report's numbers, tables and text files | tables, processed data, draft | `report/static/` | dplyr, readr |
| `09_export_html_data.R` | Puts the data and the author's text into the web page and this file | tables, processed data, draft | `docs/index.html`, `output/page_data.json`, `output/tables/explorer_check.csv`, `README.md` | dplyr, readr, jsonlite |

## AI-use statement

<!--AI-USE-->
I used Claude Code to write the R code that cleaned the data and made the charts, tables, and models. I also used it to build the report layout, web page, and GitHub files. It helped explain the charts and models when I was going through the data and also gave me feedback on my drafts. It checked my spelling and grammar. I chose the topic, approved the cleaning steps, picked the model variables, and wrote all of the report text and analysis. I checked its work by approving the cleaning decisions and chart titles, and also went through the charts one by one to ask about the data, and then made sure that it didn't change any of my wording when it was cleaning up my work.
<!--/AI-USE-->
