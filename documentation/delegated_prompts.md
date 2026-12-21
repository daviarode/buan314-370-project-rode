# Prompts given to the helper assistants, in full

The main assistant (Claude Opus) handed some work to helper assistants. `prompt_log.md` summarizes those hand-offs; the exact text is here, copied from the session record on 2026-12-20. Times are UTC dates. Course prompt numbers appear where the text names them.

## 1. NHANES download, provenance, screen

Date: 2026-12-09. Model: sonnet.

~~~~text
You are working in the R project at "[project folder]" (a BUAN 314 course project; read CLAUDE.md there first and follow it exactly — especially: never edit data/raw after download, no interpretation, report counts, UNDOCUMENTED/UNVERIFIED instead of guessing). renv is active (.Rprofile); packages available: tidyverse (incl. haven, readr, dplyr), here, janitor, digest, jsonlite. Run R with `Rscript` from the project folder. Do NOT install anything, do NOT run git commit/push, do NOT touch context/ except to read context/raw/project_instructions.md (Parts 2 and 4 describe what is required).

Project: decision-maker is a county public health director; data = CDC NHANES August 2021–August 2023 cycle (file suffix "_L"). One row = one person (SEQN). Targets: numeric = HbA1c % (glycohemoglobin); yes/no = "ever told by a doctor you have diabetes". Drivers of interest: age, sex, race/ethnicity, income-to-poverty ratio, education, BMI, health insurance, routine place for health care, diabetes treatment (insulin, pills), family history (optional), plus exam weights/design variables for a later weighted-vs-unweighted comparison.

Tasks, in order:

1. VERIFY SOURCES. Using web fetch/search, find the official CDC NHANES 2021–2023 data file pages and confirm the exact download URLs for these components (expected names, verify each): DEMO_L, DIQ_L, GHB_L, BMX_L, HIQ_L, HUQ_L, MCQ_L. For each, also find its documentation/codebook page (.htm). Expected URL pattern is like https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2021/DataFiles/DEMO_L.xpt and ..._L.htm — but confirm, don't assume. If a component does not exist for this cycle, say so and propose the closest one. Record the landing page and any "last updated"/release date shown, and the CDC statement on data use/license and the citation CDC requests (quote the sentence and give its URL).

2. scripts/01_download.R. Write it with a header comment explaining purpose, inputs, outputs. It downloads each XPT file and its documentation .htm into data/raw/ under original file names (skip download if the file exists and its SHA-256 matches the recorded value), then writes documentation/data_provenance.md: per file the URL, download date-time (with time zone), size in bytes, SHA-256, rows and columns (read the XPT with haven::read_xpt). Use relative paths via here::here(). No keys/passwords. Run it. If downloads require a click-through, stop and report exactly what is needed.

3. Complete documentation/data_provenance.md per Prompt 4.2 (fields: Source and publisher, Address and date, Version, License and citation, How obtained, File facts, What it covers, Known limits — keep the existing table format and add a per-file facts table). For every field, quote or point to the supporting sentence on the CDC page with its URL; write UNVERIFIED where you cannot find support. Note the survey's complex sample design (weights/PSU/strata) under Known limits ONLY if a CDC page says so (quote it).

4. JOIN PLAN + INSPECTION (Prompts 4.3 and 2.2; read only, save nothing in data/processed). Write documentation/data_inspection.md containing: for each file rows/cols and whether SEQN is unique; join relationship (expect one-to-one on SEQN, DEMO as the base); rows of DEMO with no match in each other file and vice versa; expected joined row count. Then for the candidate variables (find their exact names in the CDC codebooks: e.g. RIDAGEYR, RIAGENDR, RIDRETH3, DMDEDUC2, INDFMPIR, WTMEC2YR, SDMVPSU, SDMVSTRA, DIQ010, DIQ050, DIQ070, DIQ160, LBXGH, BMXBMI, HIQ011, HUQ030, MCQ300C — verify each exists in this cycle; if a name differs, use the real one and note it): type, share missing, distinct values (categoricals with value counts incl. the CDC refused/don't know codes like 7/9/77/99), min/median/mean/max (numerics). Quote each variable's label and target population/age range from the CDC codebook; UNDOCUMENTED if absent. State how many numeric and categorical variables there are and which categoricals have (or reduce to) two categories. Report the number of people aged 20+ who have a non-missing HbA1c, and among them the DIQ010 value counts. Show five sample rows of the joined candidate variables (no names/identifiers exist in NHANES beyond SEQN).

5. CORRELATION SCREEN (Prompt 2.3; read only, in memory). On adults 20+ with non-missing HbA1c (state N), code diagnosed = 1 if DIQ010 == 1 ("Yes"), 0 if DIQ010 == 2 ("No"); treat borderline (3), refused (7) and don't know (9) as missing for this screen and report how many rows that affects. Code two-category variables 0/1 (e.g. female, insured, has routine place of care) and report coding. Build the correlation matrix (pairwise complete obs) of the numeric variables + these 0/1 variables, rounded to 2 decimals; leave SEQN and weights/design vars out. For each target (LBXGH and diagnosed) list the five strongest correlates with r and pairwise N. For the strongest correlate of each target, show a table of group averages (or binned averages for numeric) with counts so we can see it isn't driven by a few extreme rows. Also show, for race/ethnicity (RIDRETH3 categories) and income-to-poverty bands (<1.3, 1.3–<3.5, >=3.5, missing), the share diagnosed and mean HbA1c with counts — numbers only. Save as documentation/correlation_screen.md. No causal wording, no interpretation.

6. Append rows to documentation/prompt_log.md (keep its table format; next number after the last row) describing this delegated task: date 2026-12-08, prompt "Delegated by orchestrator: Parts 4.1–4.3, 2.2, 2.3 for NHANES 2021–2023", what you did, files changed, model "Sonnet subagent".

Final message to me (the orchestrator): a concise report — files written; per-file rows/cols and checksums verified; join result; any variable that does not exist in this cycle and its replacement; the adults-20+-with-HbA1c N and DIQ010 counts; the top correlates per target with r and N; the race and income tables; every UNVERIFIED field; any problem or surprise. Do not interpret findings.
~~~~

## 2. Part 5.1 raw data audit

Date: 2026-12-09. Model: sonnet.

~~~~text
You are working in the R project at "[project folder]" (BUAN 314 course project). Read CLAUDE.md first and follow it exactly. Also read documentation/data_inspection.md and documentation/correlation_screen.md (earlier read-only work) and scripts/01b_inspect_and_screen.R so you reuse its join logic. renv is active; packages: tidyverse (haven, dplyr, readr, tidyr), here, janitor, digest, jsonlite. Run with `Rscript` from the project folder. Do NOT install anything, do NOT git commit/push, do NOT modify data/raw, do NOT write anything to data/processed.

Task: course Prompt 5.1, "Audit before touching anything" (report only).

Write scripts/02_audit.R (header comment: purpose, inputs, outputs; relative paths via here). It reads the seven raw XPT files in data/raw (DEMO_L, DIQ_L, GHB_L, BMX_L, HIQ_L, HUQ_L, MCQ_L), joins them left on DEMO_L by SEQN in memory, restricts nothing, and writes documentation/data_audit.md. Then run it, and add "02_audit.R" to the `scripts` vector in run_all.R after "01b_inspect_and_screen.R" (edit only that vector).

The audit must cover the variables this project uses (take labels and code meanings from the CDC .htm codebooks in data/raw, quoting them; UNDOCUMENTED if absent): SEQN, RIAGENDR, RIDAGEYR, RIDRETH3, DMDEDUC2, INDFMPIR, WTMEC2YR, WTPH2YR, SDMVPSU, SDMVSTRA, DIQ010, DIQ160, DIQ050, DIQ070, LBXGH, BMXBMI, HIQ011, HUQ030. Also list, in one table, every other column in the seven files with its type and share missing (no detail needed), so the codebook later knows what exists.

For each project variable: type as stored; share missing (on the full joined 11,933 rows AND on the analysis frame of adults aged 20+ with non-missing LBXGH, N should be 5,767); number of distinct values; numeric: min, median, mean, max; categorical: every code with its CDC meaning and count (include refused/don't-know codes 7/9/77/99/777/999 etc. as they appear).

Then a "Problems found" section listing every problem with counts on the 20+ with HbA1c frame, AND three example rows (SEQN plus the relevant columns) for each problem. At least check: duplicated SEQN; implausible values (e.g. HbA1c outside 3–20, BMI outside 12–80, age top-coding at 80, INDFMPIR top-coded at 5.0); refused/don't-know codes in every categorical; DIQ010 borderline (3); skip-pattern structure (DIQ050/DIQ070/DIQ160 asked of whom, according to the codebook, and the observed cross-tab with DIQ010); HUQ030 code 3 ("more than one place"); HIQ011 refused/don't-know; missing INDFMPIR; missing BMI among the frame; DMDEDUC2 asked of whom; columns stored as the wrong type (e.g. codes stored as numeric doubles); any variable the codebook does not explain. Also report how many in the frame would be lost by a complete-case filter on (age, sex, race, INDFMPIR, BMI, HIQ011, HUQ030, DIQ010 yes/no), and how many by each variable alone.

Constraints: report only. Fix nothing, drop nothing, save no data file. No interpretation or recommendations.

Append a row to documentation/prompt_log.md (keep the table format, next number after the last row): date 2026-12-08, prompt "Delegated by orchestrator: Part 5.1 audit", what you did, files changed, model "Sonnet subagent".

Final message to me: concise list of every problem with its count on the 20+ HbA1c frame, the complete-case loss figures, the skip-pattern facts for DIQ050/DIQ070/DIQ160/DMDEDUC2, and anything surprising. No interpretation.
~~~~

## 3. Clean data, codebook, validation

Date: 2026-12-09. Model: sonnet.

~~~~text
You are working in the R project at "[project folder]" (BUAN 314 course project). Read CLAUDE.md first and follow it exactly. Then read documentation/cleaning_plan.md (19 steps; the student approved option (a) on every row — apply exactly those, nothing else), documentation/data_audit.md, and scripts/02_audit.R / scripts/01b_inspect_and_screen.R for join code you can reuse. CDC codebooks are data/raw/*_L.htm. renv is active; packages: tidyverse (haven, dplyr, readr, forcats, tidyr), here, janitor, digest, jsonlite. Run with `Rscript` from the project folder. Do NOT install anything, do NOT git commit/push, do NOT modify data/raw.

Do course Prompts 5.3, 5.4, 5.5:

A. scripts/03_clean.R (header comment: purpose, inputs, outputs). Reads the raw XPT files needed (DEMO_L, DIQ_L, GHB_L, BMX_L, HIQ_L, HUQ_L — MCQ_L is no longer used), applies the approved steps in plan order, and after each step that changes rows prints rows before/after. Writes data/processed/nhanes_diabetes_adults.csv (and the same as .rds to keep factor levels). Requirements per plan:
 - step 2: RIDAGEYR >= 20; step 3: non-missing LBXGH. Expected rows: 11,933 → 7,809 → 5,767. If any step affects a different number of rows/values than the plan states, STOP and report rather than continuing.
 - Clear snake_case names, e.g. seqn, age_years, sex, race_ethnicity, education, income_poverty_ratio, income_band, bmi, insured, usual_place_of_care, diagnosed, borderline, insulin, pills, any_medication, hba1c_pct, hba1c_controlled, possible_undiagnosed, wt_phlebotomy (WTPH2YR), psu, strata.
 - Factors with CDC labels in a meaningful order: race_ethnicity (6 RIDRETH3 groups: Mexican American, Other Hispanic, Non-Hispanic White, Non-Hispanic Black, Non-Hispanic Asian, Other race incl. multiracial — use CDC wording, consistent order); sex; education (DMDEDUC2 levels, 9 → NA); income_band levels "Below 1.3", "1.3 to under 3.5", "3.5 and above", "Not reported" (bands on INDFMPIR: <1.3, >=1.3 & <3.5, >=3.5, NA → Not reported); insured (HIQ011 1 Yes / 2 No / 9 → NA); usual_place_of_care (HUQ030 1 or 3 → Yes, 2 → No, 7/9 → NA).
 - diagnosed = 1 if DIQ010==1, 0 if 2 or 3; borderline = 1 if DIQ010==3 else 0.
 - insulin (DIQ050), pills (DIQ070), any_medication (insulin or pills): 1/0 ONLY for diagnosed==1, NA otherwise; 7/9 → NA. hba1c_controlled = 1 if hba1c_pct < 7 among diagnosed==1, 0 if >= 7, NA if not diagnosed. possible_undiagnosed = 1 if diagnosed==0 & hba1c_pct >= 6.5 else 0.
 - Keep numeric income_poverty_ratio as recorded (top-code 5, zeros kept); BMI as recorded (incl. 11.1), NA kept; age as recorded (80 = 80+).
 - For every step, append one row to documentation/wrangling_log.md (Step | What changed | Why | Rows before | Rows after | Script), including value-level recodes with the number of values affected in "What changed" (rows before = rows after for recodes). The why comes from the plan's "Recommended, and why" column.
 - Add "03_clean.R" to the `scripts` vector in run_all.R after "02_audit.R".

B. documentation/codebook.md (Prompt 5.4): one row per variable in the processed file, with the existing column headings (Name | Label | Type | Units | Allowed values | Missing | From | Transformation | Notes). Labels and definitions quoted/paraphrased from the CDC codebook with the source file named in Notes (e.g. "DIQ_L.htm, DIQ010"); for derived variables, say how derived and cite the plan step. Ranges and share missing computed from the processed file. Record 0/1 coding for every binary. Where CDC is silent write UNDOCUMENTED. Better: write the codebook from a script (put the generator at the end of 03_clean.R or as scripts/03b_codebook.R and add it to run_all.R) so ranges/missing are never typed by hand.

C. scripts/04_validate.R (Prompt 5.5): checks only, changes nothing, stops with a clear message on failure. Tests: seqn unique; row count == 5767; every numeric variable within its codebook range; every categorical takes only its codebook levels; binary vars in {0,1,NA}; treatment/control vars NA whenever diagnosed != 1; borderline==1 implies diagnosed==0; wrangling-log row accounting adds up (parse the log); share diagnosed and counts match an independent recomputation from raw DIQ010. Print a PASS/FAIL table and also write it to documentation/validation_report.md. Add "04_validate.R" to run_all.R. If a test fails, report it — do NOT edit the test to make it pass.

D. Run `Rscript run_all.R` from a clean session and confirm it completes.

E. Append one row to documentation/prompt_log.md (table format, next number): date 2026-12-08, prompt "Delegated by orchestrator: Parts 5.3–5.5 (clean, codebook, validate) per approved cleaning_plan.md", what you did, files changed, model "Sonnet subagent".

Final message to me: rows after each step vs plan; any value-count that differed from the plan; the processed file's columns; the validation table (pass/fail); counts of diagnosed=1, borderline=1, possible_undiagnosed=1, and diagnosed people with insulin/pills/any_medication/hba1c_controlled non-missing; any UNDOCUMENTED codebook entries. No interpretation.
~~~~

## 4. Approved: HIQ011 codes 7 and 9 to NA

Date: 2026-12-09. Model: same assistant.

~~~~text
Good catch, and right to stop. The student approved: HIQ011 code 7 (Refused, 2 values) AND code 9 (Don't know, 7 values) both → NA, keeping rows (9 values total). cleaning_plan.md row 9 is corrected to say "9 = don't know (7), 7 = refused (2)" and records the approval. Apply that, and also treat refused (7/77) the same as don't know (9/99) for the other recode steps only where the plan's counts already include them — otherwise stop and report again. For step 19 log the actual joined column count (73), not 107; I'll correct the plan text. Then continue with the rest of Part A (steps 10–19), and Parts B (scripts/03b_codebook.R), C (04_validate.R + documentation/validation_report.md), D (clean run of run_all.R) and E (prompt_log row) exactly as originally specified, and send me the same final report.
~~~~

## 5. EDA tables and correlation matrix

Date: 2026-12-09. Model: sonnet.

~~~~text
You are working in the R project at "[project folder]" (BUAN 314 course project). Read CLAUDE.md first and follow it exactly (numbers only, no interpretation, counts behind every statistic, flag groups < 30, no causal wording). Read documentation/eda_plan.md (14 sub-questions + row W) and documentation/codebook.md. Data: data/processed/nhanes_diabetes_adults.rds (5,767 rows, factors already labeled). renv is active; packages: tidyverse, here, janitor, jsonlite, kableExtra. Run with `Rscript` from the project folder. Do NOT install anything, do NOT git commit/push, do NOT touch data/raw or data/processed, do NOT edit eda_plan.md's "What I expect"/"What I found" columns.

Task: course Prompt 6.2 (compute answers) and 6.4 (correlation matrix). Write scripts/05_eda_tables.R (header comment: purpose, inputs, outputs) that, for each sub-question 1–14 and row W, computes the summary table that answers it and saves it to output/tables/ as CSV named by sub-question, e.g. eda01_hba1c_distribution.csv, eda03_diagnosed_by_income.csv, ... eda14_correlation_matrix.csv, edaW_weighted_vs_unweighted.csv. Requirements:
- Every mean, median and percentage has its n (and the denominator) in an adjacent column. Percentages as numbers 0–100 rounded to 1 decimal; also keep the unrounded share column.
- Add a column flag_small_n = TRUE for any group with n < 30.
- Use codebook labels for column headings in a "label" row or as readable names (snake_case names are fine in CSV; also write a matching human-readable heading file is NOT needed — instead name columns clearly, e.g. pct_diagnosed, n_group).
- Sub-question specifics: (1) median, IQR, mean, min, max of hba1c_pct; n and % with hba1c >= 5.7 and >= 6.5. (2) % diagnosed overall; age and BMI summaries. (3) % diagnosed by income_band incl. "Not reported". (4) by race_ethnicity. (5) by income_band within race_ethnicity. (6) age group (20–29, 30–39, ..., 70–79, 80+) × income_band, % diagnosed. (7) Pearson r of hba1c_pct with age_years and with bmi with n; binned mean hba1c by age decade and by BMI category (<18.5, 18.5–<25, 25–<30, 30–<35, 35–<40, >=40) with n. (8) median, mean, IQR of hba1c by income_band and by race_ethnicity. (9) among diagnosed == 1: % any_medication and % insulin by income_band and by insured. (10) among diagnosed: % hba1c_controlled by income_band, race_ethnicity, insured. (11) % insured and % usual_place_of_care by income_band; % diagnosed by insured and by usual_place_of_care. (12) % possible_undiagnosed by income_band and race_ethnicity (denominator = all rows in group) AND among not-diagnosed rows. (13) share with income_band == "Not reported" by race_ethnicity, by age group, and % diagnosed for Not reported vs reported. (14) Pearson correlation matrix (pairwise complete) of age_years, bmi, income_poverty_ratio, hba1c_pct, diagnosed, female (1 = female), insured (1 = Yes), usual care (1 = Yes); save the matrix rounded to 2 dp and a long table of pairs with r and pairwise n; list pairs with |r| >= 0.2 sorted strongest first. (W) % diagnosed unweighted vs weighted with wt_phlebotomy (weighted.mean), overall and by income_band and race_ethnicity — point estimates only, no SEs.
- Also write documentation/eda_results.md: for each sub-question, the table(s) rendered as markdown with the counts, and flagged small groups. Numbers only.
- Heat map (Prompt 6.4): save output/figures/fig_corr_heatmap.png and .pdf, 6.5 in wide, ggplot2, value printed in each cell, diverging color scale centered on 0 (use a colorblind-safe diverging palette, e.g. blue–white–orange like scales::div_gradient_pal("#2166AC","white","#B35806") ), axis labels in plain words from the codebook labels, white background, light gridlines, caption "Source: CDC NHANES Aug 2021–Aug 2023; adults 20+ with an HbA1c result (N = 5,767); pairwise complete observations." Title: a neutral placeholder "Correlation matrix of key variables" (the student will retitle with their finding later). Record in documentation/codebook.md? NO — the 0/1 coding of female/insured/usual care for the matrix must be noted in eda_results.md and as a comment in the script (codebook.md is generated by 03b_codebook.R; don't edit it).
- Compare with the Part 2 screen (documentation/correlation_screen.md): list any correlation that changed by more than 0.05 after cleaning and the cleaning step responsible (borderline coded 0 is a likely one). Put this in eda_results.md.
- Add "05_eda_tables.R" to the scripts vector in run_all.R after "04_validate.R" and run `Rscript run_all.R` from a clean session to confirm everything still passes.
- Append one row to documentation/prompt_log.md (table format, next number after the last row): date 2026-12-08, prompt "Delegated by orchestrator: Parts 6.2 and 6.4 (EDA tables, correlation matrix, heat map)", what you did, files changed, model "Sonnet subagent".

Final message to me: list of tables written; for each sub-question the headline numbers (with n) exactly as computed; the |r| >= 0.2 pairs; any small-n flags; correlation changes > 0.05 vs the screen. No interpretation.
~~~~

## 6. Fit OLS and LPM models

Date: 2026-12-09. Model: sonnet.

~~~~text
You are in a git worktree of the BUAN 314 course project (an R project). Read CLAUDE.md, documentation/model_plan.md (the student's decisions — follow exactly), documentation/codebook.md and the Part 8 section of the course instructions if present (context/ is NOT in the worktree; the requirements are restated below). Data: data/processed/nhanes_diabetes_adults.rds (5,767 rows; factors labeled).

R environment: the renv project library is not present in a worktree, so run R as `Rscript --no-init-file <script>` from the worktree root (this skips .Rprofile and uses the system library, which has tidyverse, broom, here, jsonlite, kableExtra). Do NOT install anything. Do NOT edit: run_all.R, README.md, CLAUDE.md, documentation/prompt_log.md, documentation/codebook.md, data/. Only create/modify the files listed below. Commit your work on the worktree branch at the end with a clear message ending with the line "Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>". Do not push.

Write scripts/07_models.R (header comment: purpose, inputs, outputs; paths via here::here()). Two OLS models with lm(), all rows of the processed data, no split, no selection, no transformations:
 M1 (regression problem): hba1c_pct ~ age_years + bmi + income_band + race_ethnicity
 M2 (classification problem, linear probability model): diagnosed ~ age_years + bmi + income_band + race_ethnicity
 Reference categories: income_band = "3.5 and above"; race_ethnicity = "Non-Hispanic White" (use relevel/fct_relevel inside the script on a copy; don't change saved data).
For each model save to output/tables/:
 - model1_estimates.csv / model2_estimates.csv: term, readable label (codebook labels, e.g. "Income band: Below 1.3 (vs 3.5 and above)"), estimate, std.error, t, p.value, 95% CI.
 - model_fit.csv: for both models: n used, rows left out for missing values and which variable caused it (should be bmi, 81), R-squared, adjusted R-squared; M1 RMSE in HbA1c percentage points; M2: min and max predicted probability, number and share of predictions < 0 and > 1, mean predicted probability vs share of yes rows (must be equal in OLS with intercept — verify and report both).
 - model2_classification.csv: 2x2 table of predicted (>= 0.5 = yes) vs actual, share classified correctly, and the share correct from always guessing the majority category ("no").
 - model_equations.tex is NOT needed; instead write output/tables/model_equations.txt with each fitted equation written out with estimated numbers (3 decimals) and readable labels.
 - model_scenarios.csv: predictions from both models for the 3 scenario cases in model_plan.md (case number, all predictor values, predicted HbA1c %, predicted probability), flag any predictor value outside the observed range.
 - model_handcheck.csv: three actual rows (use set.seed(314) then sample 3 row indices from the rows used), predictor values, prediction worked out step by step from the coefficients (show the sum of terms), the lm() prediction, and the actual value — they must match to 1e-8.
Figures (save PNG and PDF, 6.5 in wide, white background, light gridlines, text legible on a slide; if scripts/00_style.R exists in the main project later it will be wired in, so for now define a minimal theme at the top of 07_models.R using theme_minimal(base_size = 12)): 
 - output/figures/fig_m1_pred_vs_actual: predicted vs actual HbA1c with 45-degree line (points with alpha for overplotting).
 - output/figures/fig_m1_resid_vs_pred: residuals vs predicted.
 - output/figures/fig_m2_pred_prob_by_actual: distribution of predicted probability shown separately for actual yes and actual no rows (e.g. overlaid density or side-by-side histograms; mark 0, 0.5 and 1).
 Use neutral, descriptive titles (the student writes finding titles later) and captions: "Source: CDC NHANES Aug 2021–Aug 2023; adults 20+ with HbA1c and BMI (N = <n used>)". Note: cairo isn't available; use ggsave(..., device = pdf) for PDFs.
Also write documentation/model_results.md: numbers only (no interpretation, no causal words) — the two fitted equations, estimate tables, fit tables, classification table, out-of-range predictions, scenario table with any extrapolation flags, the hand-check table, and a table comparing each slope's observed sign with the student's expected sign from model_plan.md (columns: predictor, expected, observed sign, matches? yes/no). Do NOT write sentences interpreting slopes — the student writes those.
Run the script and confirm it completes.

Final message to me: n used and rows dropped; both fitted equations; R², adj R², RMSE; LPM min/max prediction, count/share outside [0,1], mean predicted vs share yes; the 2x2 table, accuracy vs majority baseline; scenario predictions with flags; hand-check match status; expected-vs-observed sign table; the worktree branch name and commit hash. No interpretation.
~~~~

## 7. Build style and figure set

Date: 2026-12-09. Model: sonnet.

~~~~text
You are in a git worktree of the BUAN 314 course project (an R project). Read CLAUDE.md, documentation/eda_plan.md, documentation/eda_results.md, documentation/codebook.md and scripts/05_eda_tables.R (for how groups are built). Data: data/processed/nhanes_diabetes_adults.rds (5,767 rows; factors labeled). Summary tables already exist in output/tables/eda*.csv; the correlation heat map already exists (output/figures/fig_corr_heatmap.*, made by 05_eda_tables.R).

R environment: the renv project library is not present in a worktree, so run R as `Rscript --no-init-file <script>` from the worktree root (system library has tidyverse, here, jsonlite). Do NOT install anything. Do NOT edit: run_all.R, README.md, CLAUDE.md, documentation/prompt_log.md, documentation/codebook.md, data/, scripts/05_eda_tables.R, or anything about models. Commit your work on the worktree branch at the end with a clear message ending with "Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>". Do not push.

Course figure standards (Part 7), which every figure must meet: the title states the finding (see TITLES below); both axes labeled in plain words with units; categories in a meaningful order (income bands low→high then "Not reported"; race groups in a fixed order); color carries meaning, is colorblind-safe, and the same category has the same color in every figure; one style throughout; white background, light gridlines, no 3-D, no decoration; caption with data source and the number of rows shown; text legible on a slide. Save every figure as PNG (300 dpi) and PDF, 6.5 inches wide (height as needed, typically 4–5 in). cairo is unavailable: use ggsave(..., device = pdf) for PDFs.

1. scripts/00_style.R: defines theme_project() (based on theme_minimal(base_size = 12), white background, light major gridlines only, bold left-aligned title, caption size 9) and named color vectors: col_income (4 levels incl. "Not reported" in a neutral gray), col_race (6 levels), col_diagnosed (No/Yes), using colorblind-safe palettes (e.g. Okabe–Ito for race; a sequential-ish but distinguishable set for income). It must also write docs/colors.json (category → hex for every palette) so the HTML report can use identical colors. Make a sample figure output/figures/fig00_palette.png showing every category in its color. In a comment, state how you checked CVD safety (e.g. Okabe–Ito is designed for it; or computed deltaE under simulated deuteranopia/protanopia if a package is available — no installs).

2. scripts/06_figures.R: sources 00_style.R; reads the processed data (draws from processed data; you may also read output/tables for numbers). Each figure is tied to an EDA sub-question and named accordingly. Make these seven (the heat map is the eighth, already done):
 fig01_hba1c_hist: histogram of hba1c_pct with dashed vertical lines at 5.7 and 6.5 labeled "Prediabetes range starts (5.7%)" / "Diabetes threshold (6.5%)"; x limited sensibly (note how many values beyond the shown range in the caption if you clip).
 fig03_diag_by_income: bar chart of % diagnosed by income band, with "n = " labels, ordered low→high then Not reported.
 fig05_diag_income_by_race: dot plot of % diagnosed by income band (color) within each race/ethnicity group (rows) — three variables.
 fig06_diag_age_by_income: line chart of % diagnosed by age group (x) with one line per income band (color) — three variables.
 fig07_hba1c_vs_bmi: scatter of HbA1c (y) vs BMI (x), color = diagnosed (Yes/No), points with low alpha, plus a loess or linear smoother per group — three variables; note N shown.
 fig08_hba1c_by_race: box plots of HbA1c by race/ethnicity (y axis may be limited to e.g. 4–10 with the number of points outside stated in the caption; do NOT drop points from the statistics — use coord_cartesian, not scale limits).
 fig10_control_by_group: among diagnosed only, dot plot of % with HbA1c < 7% by income band and by insurance status (two facets or grouped), with n labels.
 TITLES: the course says titles state the finding in the student's words, which we don't have yet. So: read titles from documentation/figure_titles.csv (columns: figure, title, subtitle). Create that CSV with, for each figure, a FACTUAL candidate title built only from computed numbers (e.g. "Diagnosed share is 18.5% in the lowest income band vs 10.2% in the highest") — no causal words, no adjectives like "alarming" — and set a column `status` = "assistant draft — student to approve or rewrite". 06_figures.R must use the CSV, so the student's edits flow into the figures on rerun.
 For each figure, print the summary table behind it and a line listing which variable is mapped to x, y, color, size, shape and facet, and the type of each.

3. Run 00_style.R and 06_figures.R. Then open (read) each PNG you produced and critically check it against the standards and the four mapping questions (axes; color/size/shape use; facet vs overlay; does each mapping suit the variable type). Fix problems you find (legibility, overlap, ordering, label clipping). Note what you fixed.

4. Write documentation/figure_review.md: one row per figure (incl. the heat map): file, sub-question, chart form, variables and their mappings with types, the numbers behind it (with n), what you fixed, and any remaining issue. Also confirm the count: ≥6 figures, ≥4 chart forms, ≥2 showing 3+ variables.

Final message to me: list of figure files; chart forms; which show 3+ variables; the draft titles; the palette and how CVD safety was checked; problems fixed and any remaining; worktree branch name and commit hash.
~~~~
