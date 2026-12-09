# Project rules

This is a course project in exploratory data analysis (BUAN 314, Dr. Levkoff, Fall 2026). I am the analyst and decision-maker. You write and run the code. I am not a programmer, so explain what you did in plain English.

Start every session by reading `PROJECT_STATE.md` and `PROJECT_PLAN.md`. The course instructions are in `context/raw/project_instructions.md` (not committed). Where anything conflicts, the course instructions win.

## Tools
- Language: R for all data work, analysis, models and figures. Do not switch languages. Package versions are recorded with renv (`renv.lock`).
- Visualizations are prototyped with ggplot2 (plotly only for quick interaction trials in `scratch/`). The finished versions are saved by the numbered scripts as PNG and PDF, 6.5 inches wide, in `output/figures/`. Those files are the ones used in the LaTeX report and the slides. Quick trials go in the scratch folder.
- All figures load `scripts/00_style.R` (one theme and a fixed color per category). The same colors are written to a file the HTML report uses.
- The HTML report shows the same visualizations, rebuilt in its own CSS and JavaScript. Do not paste image files into it.
- The static report is LaTeX (pdfLaTeX, standard packages only), compiled in Overleaf. Every number in it comes from `report/static/numbers.tex` or a `.tex` table written by `scripts/08_report_assets.R`. No number is typed by hand. No code appears in the report.
- The interactive report is one hand-written HTML file (`docs/index.html`) with its CSS and JavaScript inside it. No page generators, no notebooks exported to HTML, no libraries loaded from the web. Its data block is written by `scripts/09_export_html_data.R`.
- Use paths relative to the project folder (the `here` package). Set a seed wherever anything is random.
- `run_all.R` at the top level runs every numbered script in order from a clean session.

## Data
- Data source: CDC NHANES, August 2021 – August 2023 cycle (use terms: NCHS Data User Agreement). One row = one person (SEQN).
- Never change, rename or delete anything in data/raw.
- Every change to the data happens in a numbered script in scripts/, never by hand and never in a one-off command.
- Never drop rows, drop columns, fill in missing values or recode categories unless I have approved that specific step.

## Documentation (do this without being asked)
- After any step that changes rows or columns, add a row to documentation/wrangling_log.md: step number, what changed, why, rows before, rows after, script name.
- Whenever a variable is created, renamed or recoded, update documentation/codebook.md.
- After each prompt, add an entry to documentation/prompt_log.md: date, my prompt as I wrote it, a one-line summary of what you did, the files you changed. Note which model or subagent did the work.
- Take variable definitions from the source's data dictionary. If something is undocumented, write UNDOCUMENTED. Do not guess.

## Models
- Models are ordinary linear regressions only, fitted on all rows of the processed data. That includes the classification problem, which uses a linear probability model. Do not use any other kind of model. Do not split the data or choose variables automatically.

## Results
- Report numbers and where you saved them. Give the count behind every average and percentage. Flag any group with fewer than 30 rows.
- Do not interpret findings or write conclusions for me unless I ask. Do not write my problem statements, report prose or postmortem. You may give me fact sheets (numbers, tables, checklists) and list problems in my text.

## Git and safety
- Ask before installing software, deleting any file, pushing, or creating anything on GitHub.
- No passwords, keys or personal information in any file. `context/` stays out of the repository.
- When a step is finished and checked, commit with a message that says what changed and why. Never rewrite history.
