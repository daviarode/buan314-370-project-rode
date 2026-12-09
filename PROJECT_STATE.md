# PROJECT_STATE (updated 2026-12-08, late session 1)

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
1. User: go/no-go on scorecard; OK to delete stale data/raw/checksums.csv; GitHub username + commit name/email + last name; run gh auth login.
2. First commit, create public repo buan314-370-project-<lastname> (ask), push.
3. User writes 3 problem statements → Prompt 1.4 list-only critique → proposal.md (Milestone 1–2 done).
4. Part 5 (Thu 12/10): 02_audit.R, cleaning plan with 'My decision' column (decisions: borderline DIQ010; age 20+ & HbA1c non-missing; income bands + missing group; HUQ030 'more than one place'; refused/don't know codes).

## Open questions
- GitHub username / account; Overleaf account exists?
- Exact due time and submission location (Canvas has no assignment) → draft email to Dr. Levkoff.
- Chrome blocked a second automatic download (case-study R examples + Overleaf guide HTML); optional.

## Decisions
- Course spec overrides the kickoff prompt (layout, OLS-only, no AI-written interpretation). See COURSE_CONTEXT.md §8.
- NHIS avoided (class dataset). No lme4/glmnet/caret/tidymodels.
