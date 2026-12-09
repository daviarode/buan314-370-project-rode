# PROJECT_STATE (updated 2026-12-08, end of session 1)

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

## Next
1. Student fills in "What I expect" in documentation/eda_plan.md (14 sub-questions; may delete rows).
2. Part 6.2: 05_eda_tables.R → output/tables (counts behind every %, flag < 30), + weighted vs unweighted table (row W); Part 6.4 correlation matrix + heat map.
3. Part 7 (00_style.R palette + 06_figures.R) and Part 8 (07_models.R) in parallel worktrees (Sonnet), merged by Opus.
4. Every push needs the student's OK.

## Milestone status (2026-12-08)
- M1/M2 done (statements = draft 1 kept per instructor's in-class change; scorecard GO; repo live; provenance).
- M3 done: data/processed/nhanes_diabetes_adults.{csv,rds} 5,767 x 21; codebook; wrangling log; 43/43 validation. Pushed (c7b1acd).

## Open questions
- Student's full name (README/report) still pending; Overleaf account exists?
- Exact due time and submission location (Canvas has no assignment) → draft email to Dr. Levkoff.
- Chrome blocked a second automatic download (case-study R examples + Overleaf guide HTML); optional.

## Decisions
- Repo: https://github.com/daviarode/buan314-370-project-rode (public), git identity daviarode / noreply email. Raw NHANES files committed (student chose to keep them in).
- NHANES GO (student, 2026-12-08). Stale data/raw/checksums.csv git-ignored (deletion not approved).
- Course spec overrides the kickoff prompt (layout, OLS-only, no AI-written interpretation). See COURSE_CONTEXT.md §8.
- NHIS avoided (class dataset). No lme4/glmnet/caret/tidymodels.
