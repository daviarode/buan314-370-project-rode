# PROJECT_STATE (updated 2026-12-20)

**Deadline:** extended to today, 2026-12-20 (as reported by the student; exact time not known). **Presentation waived** by the instructor (as reported by the student); whether the slides PDF is still wanted is not confirmed.

**Student is now writing**, following a private checklist (context/MY_CHECKLIST.md): proposal five-part table, eda_plan columns, report/draft/report_draft.md (21 slots), postmortem.

## Done
- Environment: R 4.6.1, git 2.39. Installed R pkgs renv, janitor, plotly, here, kableExtra, jsonlite, digest. TinyTeX at ~/Library/TinyTeX (pdflatex works).
- Canvas intake through Claude in Chrome (course 28798): context/COURSE_CONTEXT.md; context/raw/{project_instructions.md (full text), syllabus.md, announcements.md, canvas_inventory.md}; context/raw/canvas_files/BUAN_314_370_PROJECT_INSTRUCTIONS.html.
- Interview: due ~Mon 12/14 (2:30pm section; Exam 2 that day 2–4pm); topic chosen (NHANES 2021–23; HbA1c + diagnosed; county public health director; scope = income & race, treatment, insurance/access). Writing mode: fact sheets + student writes all prose.
- PROJECT_PLAN.md drafted.

## Done (build)
- Plan approved. Repo skeleton (course layout), CLAUDE.md, .claude/settings.json, documentation skeletons, renv (hydrated), git init (NO commits yet: git identity unset).
- gh 2.106.1 in ~/.local/bin (user must run `gh auth login`).
- Part 4/2: scripts/01_download.R + 01b_inspect_and_screen.R; data/raw has 7 XPT + 7 HTM; provenance, inspection, correlation screen, scorecard evidence (proposed: GO, 2 concerns).
- Draft instructor email: context/email_to_levkoff_DRAFT.md.

## Built 2026-12-20 (report, web page, README)
- `scripts/00_draft.R` reads the student's text from `report/draft/report_draft.md` by comparing it with `scripts/templates/report_draft_template.md` (do not edit the template). `08_report_assets.R` fills `report/static/`; `09_export_html_data.R` fills `docs/index.html` and the README blocks. After any writing: run 08 and 09, compile, check.
- `report/static/main.tex` compiles locally with no errors. With about 2,400 words of test text it is 14 pages including the title page (limit 10-14), so there is little room beyond that.
- `docs/index.html`: 11 redrawn figures (4 interactive) and the explorer. 19 independent checks of page and report numbers passed. Checked at phone and desktop width.
- License, citation and weight unit settled from CDC pages. Helper-model instructions exported to `documentation/delegated_prompts.md`.

## Next
1. Student types in a private Google Doc, "My diabetes report (BUAN 314)", in their own Drive (find it with the Drive connector). To bring the text in: export as text/plain, run `scripts/00_import_writing.R <file>`, then 08 and 09. Never recreate that Doc: it holds their writing. `report/draft/MY REPORT.rtfd` is an unused earlier copy. Student: 21 slots in the draft, full name, proposal five-part table, eda_plan columns, postmortem (no AI).
2. Student approval still needed: titles of the three model figures (figure_titles.csv), web-page plan, push, GitHub Pages (main, /docs).
3. Then: list-only review (Prompts 6.3, 8.5), number audit (10.2), Overleaf upload and PDF into `report/`, fresh-copy test (9.3), published-page check (11.6), evidence tally (13.1).

## Milestone status (2026-12-08)
- M1/M2 done (statements = draft 1 kept per instructor's in-class change; scorecard GO; repo live; provenance).
- M4 (EDA/figures) and M5 (models) built 2026-12-08: 26 EDA tables, 8 figures (7 forms, 4 with 3+ variables; titles approved by student), OLS + LPM (n = 5,686; 81 lacking BMI left out; all expected signs matched). Pushed 2026-12-08.
- M3 done: data/processed/nhanes_diabetes_adults.{csv,rds} 5,767 x 21; codebook; wrangling log; 43/43 validation. Pushed (c7b1acd).

## Open questions
- Fresh-copy test not run (needs a push first).
- Student's full name (README/report) still pending; Overleaf account exists?
- Exact due time and submission location (Canvas has no assignment) → draft email to Dr. Levkoff.
- Chrome blocked a second automatic download (case-study R examples + Overleaf guide HTML); optional.

## Decisions
- Repo: https://github.com/daviarode/buan314-370-project-rode (public), git identity daviarode / noreply email. Raw NHANES files committed (student chose to keep them in).
- NHANES GO (student, 2026-12-08). Stale data/raw/checksums.csv git-ignored (deletion not approved).
- Course spec overrides the kickoff prompt (layout, OLS-only, no AI-written interpretation). See COURSE_CONTEXT.md §8.
- NHIS avoided (class dataset). No lme4/glmnet/caret/tidymodels.
- Model predictors (student, before fitting): age, BMI, income band (ref 3.5+), race/ethnicity (ref NH White); same set for both models; sex left out. Scenarios: the 3 in model_plan.md kept.
- Heat map restyled with project theme (student OK).
