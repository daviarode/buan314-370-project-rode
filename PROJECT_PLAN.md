# PROJECT_PLAN: BUAN 314 course project (diabetes, income, race and treatment)

Status: **DRAFT, awaiting your approval** (2026-12-08). Course context: `context/COURSE_CONTEXT.md`.

## 1. Goal and definition of done
Submit by **Mon 12/14 (2:30pm section; also your Exam 2 day, 2–4pm)** a public GitHub repo whose README links to:
1. a LaTeX static report **compiled in Overleaf** (PDF also in `report/`),
2. a one-file hand-written interactive HTML report live on **GitHub Pages**,
3. your **recorded 18–22 min presentation** (slides PDF in `presentation/`),
4. the replication package (fresh clone reproduces everything) and your **postmortem**.

"Done" = every item in §4's rubric map is checked, the number audit and HTML audit are clean, and the fresh-copy test passes.
**Target: everything except the recording finished by Sat 12/12 night**, so Sunday is for your postmortem, rehearsal and recording, and you keep time to study for Exam 2.

## 2. Topic as chosen (you will write the final wording of all three statements)
- **Decision-maker:** a county public health director deciding where to aim diabetes screening and outreach.
- **Data:** CDC **NHANES Aug 2021–Aug 2023** (public domain, about 10k+ people with exam/lab data). One row = one person (SEQN). Tables are joined 1:1 on SEQN: demographics (age, sex, race/ethnicity, income-to-poverty ratio), diabetes questionnaire (ever told; insulin; pills), glycohemoglobin (HbA1c %), body measures (BMI), health insurance, usual source of care. *Exact files and variable names are verified in Part 2, not assumed.*
- **Descriptive scope:** (a) diagnosis rate and HbA1c by income group and race/ethnicity, including within-group comparisons; (b) treatment among the diagnosed (insulin and pill use, HbA1c control) by income, race and insurance; (c) insurance and usual source of care as access measures.
- **Predictive:** numeric target **HbA1c (%)**; yes/no target **ever told you have diabetes**; both OLS (the second as a linear probability model), all rows, no split.
- **Prescriptive (proposal only):** allocate a fixed screening budget across groups to maximize undiagnosed cases found.
- **Class datasets are off limits.** NHIS was used in Case Study IV, so we avoid it.

### Statistical decisions and open design issues (I propose; you decide at the marked checkpoint)
| Issue | My proposal | Decided at |
|---|---|---|
| Population | Adults 20+ with an HbA1c result (diabetes questions and lab both apply) | Cleaning plan (Part 5) |
| Income groups | Income-to-poverty ratio bands <1.3 / 1.3–3.5 / >3.5 (standard program cut points, so the bands mean something). Missing income kept as its own "Not reported" group vs. dropped | Cleaning plan |
| Survey weights | The course requires unweighted OLS. I add **one** table of weighted vs. unweighted diagnosis rates so the limitations section can say how much representativeness matters | Part 6 |
| Moment of prediction | "At outreach planning, before any lab test," so predictors are limited to things known without a blood draw (age, income, race, insurance, BMI). Diagnosis status must not predict HbA1c, and HbA1c must not predict diagnosis (leakage) | Part 8 (you choose the predictors) |
| Treated people's HbA1c | Treatment lowers HbA1c. This gets flagged in the HbA1c model's limitations, and the treatment sub-questions look at control among the diagnosed separately | Part 6/8 |
| LPM cutoff 0.5 | With a base rate around 12–15% this will predict few yeses. We report it plainly next to the majority baseline, as the course requires | Part 8 |
| Race/ethnicity framing | Association language only, groups under 30 flagged, and the limitations note that race works as a proxy for exposures that aren't measured | Report |

## 3. Milestones and calendar
| Date | Work (course Parts) | Needs you |
|---|---|---|
| **Tue 12/8 (tonight)** | Approve plan; repo skeleton + CLAUDE.md + logs (P3); GitHub auth | Approve; GitHub username + `gh auth login` |
| **Wed 12/9** (open class session) | Script download NHANES + provenance (P4); inspect, correlation screen, viability scorecard (P2) | **Go/no-go on the scorecard**; write your 3 problem statements (I run the list-only critique, Prompt 1.4) |
| **Thu 12/10** | Audit, cleaning plan (P5) → you fill in "My decision" → clean, codebook, validation; EDA plan with 10–12 sub-questions (P6) | Cleaning decisions; "what I expect" column |
| **Fri 12/11** | EDA tables + correlation matrix; ≥6 figures + style/palette (P6–7); candidate predictors → you choose → fit both models (P8). *Parallel worktrees: figures / models* | Approve figure set; choose predictors + expected signs; "what I found" in your words |
| **Sat 12/12** | You draft report prose from my fact sheets → I typeset LaTeX, compile locally, upload zip to Overleaf, recompile (P10). *Parallel worktree:* HTML report + GitHub Pages (P11). Fresh-copy test (P9). Slides PDF with the same figures (P12) | Report prose; review HTML; review final PDF |
| **Sun 12/13** | Postmortem evidence tally (P13.1) → **you write the postmortem without me open**; storyboard + cue words; **you record** (Zoom) and upload | Postmortem, rehearsal, recording, YouTube link |
| **Mon 12/14 AM** | Final rubric checklist; README links; final push | **You submit the repo link** (where? see §7) |

## 4. Rubric → where it is satisfied
| Rubric item (weight) | Artifact |
|---|---|
| Problem framing (10%) | `documentation/proposal.md`, README, report §1, HTML intro: **your wording** |
| Data & provenance (10%) | `scripts/01_download.R`, `documentation/data_provenance.md` (checksums), scorecard in `proposal.md` |
| Preparation & codebook (10%) | `02_audit.R` → `data_audit.md`; cleaning plan with your decisions; `03_clean.R`; `wrangling_log.md`; `codebook.md`; `04_validate.R` |
| EDA & figures (15%) | `eda_plan.md`; `05_eda_tables.R` → `output/tables`; `06_figures.R` + `00_style.R` → ≥6 figs/≥4 forms/≥2 with 3+ vars, PNG+PDF 6.5in; heat map |
| Models (10%) | `07_models.R`: estimates, equations, R², RMSE, 2×2 table, outside-[0,1] share, required plots, 3 scenarios, hand-checked predictions |
| Replication & VCS (10%) | `run_all.R`, renv.lock, README script table, fresh-clone test, daily commits |
| Static report (10%) | `report/static/` (main.tex + sections, `numbers.tex` macros and `.tex` tables generated by `08_report_assets.R`), compiled in Overleaf, number audit clean |
| Interactive report (10%) | `09_export_html_data.R` writes data into `docs/index.html`; ≥3 interactive + explorer; offline; Pages URL |
| Presentation (10%) | `presentation/slides.pdf` + link; **you** present |
| Postmortem (5%) | `postmortem_evidence.md` (assistant counts only) → `postmortem.md` (**you**) |

## 5. Repo layout (course-mandated, Part 3)
```
buan314-370-project-<lastname>/
  README.md  CLAUDE.md  run_all.R  renv.lock  .gitignore
  data/raw/ (as downloaded, never edited)   data/processed/
  documentation/ proposal, data_provenance, data_audit, codebook, wrangling_log,
                 prompt_log, eda_plan, interactive_plan, postmortem(_evidence) .md
  scripts/ 00_style.R 01_download.R 02_audit.R 03_clean.R 04_validate.R 05_eda_tables.R
           06_figures.R 07_models.R 08_report_assets.R 09_export_html_data.R
  output/tables/  output/figures/
  report/static/ (main.tex, sections/, figures/, tables/, numbers.tex, references.bib)  report/<final>.pdf
  presentation/  docs/index.html
  context/ (this course intake, kept out of the public repo via .gitignore)
```
The CLAUDE.md is the course template, filled in for R + NHANES. "No number typed by hand": R writes `numbers.tex` (`\newcommand` macros) and the LaTeX tables. Every number in the report and the HTML comes from a script.

## 6. Delegation plan
| Work | Who | Model | Where |
|---|---|---|---|
| Plan, stats decisions, cleaning/model proposals, integrating, merging, all talk with you | me | Opus | main checkout |
| R scripts 01–05 (download, audit, clean, validate, EDA tables) | subagent | **Sonnet** | main (sequential: each depends on the last) |
| Figures (00_style, 06) ‖ models (07) | 2 subagents | **Sonnet** | worktrees `wt-figures`, `wt-models` (disjoint files), merged by me |
| LaTeX typesetting of **your** text + 08 assets ‖ HTML report + 09 export | 2 subagents | **Sonnet** | worktrees `wt-report` (report/static, 08) ‖ `wt-html` (docs/, 09) |
| Rubric/methods critique before the write-up (list-only) | reviewer | **Sonnet** | read-only |
| Run run_all.R + report, number audit (10.2), HTML audit (11.5), link checks, log-gap checks, fresh-copy test | runners | **Haiku** | read-only / temp folder |
| Canvas re-checks (new announcements) | runner | Haiku + Chrome | read-only |
Only I edit `run_all.R`, `README.md` and `CLAUDE.md`, so no two agents ever touch the same file.

## 7. Where you are needed (everything else I just do)
1. **Approve this plan.**
2. **GitHub:** your username; I install GitHub's official `gh` binary into `~/.local/bin` (no Homebrew/admin), and **you** run `gh auth login`. I ask before creating the public repo and before enabling Pages.
3. **Overleaf (default Route A, free plan):** you stay signed in to Overleaf in the Chrome tab group; I upload the zip, recompile and verify. I found no evidence that USD has Overleaf Professional.
4. The course-mandated decisions: problem statement wording, scorecard go/no-go, cleaning decisions, "what I expect / found", predictor choice + expected signs, **all report prose** (from my fact sheets), postmortem, recording.
5. Your review checkpoints (default: all four): dataset go/no-go, figure set, HTML before publishing, final PDF.
6. **Submission location:** Canvas has no assignment for the project. I'll draft a 3-line email to Dr. Levkoff confirming the deadline and where the repo link goes; **you send it**. I never submit or post for you.
7. Optional: allow "automatic downloads" for sandiego.instructure.com in Chrome so I can fetch the case-study R example files (Chrome blocked them; nice-to-have only).

## 8. Working rules (proposed `.claude/settings.json` + standing rules)
- **Allowed without asking:** run `Rscript`/`R`, `pdflatex`/`latexmk`, local `git add/commit/status/log/diff/branch/worktree`, read/write inside this project, read-only Canvas pages.
- **Ask every time:** `git push`, creating the GitHub repo or Pages, installs, deleting files, anything in Overleaf beyond upload/recompile, any email/post/submission.
- **Never:** edit `data/raw`, rewrite git history, write your interpretation or postmortem, touch other Canvas courses, submit on Canvas.
- **AI disclosure:** every prompt (including tonight's intake) goes into `documentation/prompt_log.md`. Both reports end with your AI-use statement naming Claude Code (Opus 5.5 orchestrating, Sonnet/Haiku subagents), what it did, and how you checked it.
- **Notifications:** I message you here when a checkpoint is waiting on you (push notification if you're away). `PROJECT_STATE.md` is updated at the end of every session.
