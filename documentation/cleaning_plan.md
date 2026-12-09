# Cleaning plan (Prompt 5.2), proposed 2026-12-08

Prepared by the assistant (Opus) from `data_audit.md`. Nothing here has been carried out. Counts are on the analysis frame (adults 20+ with an HbA1c result, N = 5,767) unless stated. **"My decision" is filled in by the student.** Where a value is missing or implausible, keeping the row and marking the value missing is always listed as an option.

| # | Problem / need | Evidence | Options | Recommended, and why | Rows / values affected | My decision |
|---|---|---|---|---|---|---|
| 1 | Seven tables must become one | SEQN unique in all files; 1:1 joins | (a) left-join all to DEMO_L on SEQN; (b) inner join | (a): no row is lost or duplicated by the join itself | 11,933 rows, 0 change || (a) approved by student, 2026-12-08 |
| 2 | Population | Education is asked of ages 20+ only; HbA1c is measured only in the lab subsample | (a) keep ages 20+; (b) keep 18+; (c) keep all ages | (a): adult diabetes is the scope, and education is defined only for 20+ | 11,933 → 7,809 || (a) approved by student, 2026-12-08 |
| 3 | Rows with no HbA1c | 2,042 adults 20+ have no lab result (not in the lab subsample, or no blood draw) | (a) drop them; (b) keep them with HbA1c missing | (a): both targets and every model must use the same people, and the descriptive results should match the modeled rows | 7,809 → 5,767 || (a) approved by student, 2026-12-08 |
| 4 | DIQ010 = 3 "Borderline" | 213 | (a) code as **not diagnosed** (0) and keep a `borderline` flag; (b) set diagnosed to missing and keep the row; (c) drop the rows | (a): the target is "told you **have** diabetes," and borderline is not that; this keeps all 5,767 rows | 213 values || (a) approved by student, 2026-12-08 |
| 5 | Income-to-poverty ratio missing | 738 (12.8%) | (a) keep rows; income band = "Not reported"; numeric ratio left missing; (b) drop rows | (a): dropping would lose 1 in 8 people, and non-response may itself differ by group (shown in the EDA) | 738 values || (a) approved by student, 2026-12-08 |
| 6 | Income-to-poverty is top-coded at 5.0 and bottom at 0 | 1,288 at 5.0; 47 at 0 | (a) keep as recorded, document; (b) set to missing | (a): CDC defines 5.0 as "5 or more"; bands are unaffected | 0 changed || (a) approved by student, 2026-12-08 |
| 7 | Income bands | Needed for group comparisons | (a) < 1.3 / 1.3 to < 3.5 / ≥ 3.5 / Not reported; (b) quintiles; (c) < 1 / 1–2 / 2–4 / ≥ 4 | (a): 1.3 and 3.5 are standard program-eligibility cut points, so the bands mean something; every band has ≥ 1,000 people | new variable || (a) approved by student, 2026-12-08 |
| 8 | Usual place of care, HUQ030 | 1 = yes (one place), 2 = none, 3 = more than one place (34), 7 = refused (1) | (a) yes = 1 or 3, no = 2, refused → missing; (b) code 3 as missing; (c) keep three categories | (a): "more than one place" still has a usual place of care | 34 recoded, 1 → missing || (a) approved by student, 2026-12-08 |
| 9 | Health insurance, HIQ011 | 9 = don't know (9) | (a) set to missing, keep row; (b) drop row | (a) | 9 values || (a) approved by student, 2026-12-08 |
| 10 | BMI missing | 81 | (a) keep row, BMI missing; (b) drop | (a): only the HbA1c/diagnosis model would leave them out, and that is reported | 81 values || (a) approved by student, 2026-12-08 |
| 11 | BMI 11.1 (below the 12 screen) | 1 row (SEQN 141941) | (a) keep as measured, flag; (b) set to missing | (a): a measured value just below an arbitrary screen; no evidence of error | 1 value || (a) approved by student, 2026-12-08 |
| 12 | Age top-coded at 80 | 321 | (a) keep as 80, document; (b) drop | (a): CDC codes 80 as "80 or older" | 0 changed || (a) approved by student, 2026-12-08 |
| 13 | Education, DMDEDUC2 | 9 = don't know (2) | (a) set to missing; (b) drop | (a) | 2 values || (a) approved by student, 2026-12-08 |
| 14 | Codes stored as numbers | 9 categorical variables are numeric doubles | (a) convert to labeled factors using CDC labels, in a meaningful order | (a): required for correct tables and plots | type change only || (a) approved by student, 2026-12-08 |
| 15 | Create `diagnosed` (0/1) | from DIQ010 after step 4 | (a) 1 = Yes, 0 = No or Borderline | (a) | new variable || (a) approved by student, 2026-12-08 |
| 16 | Create treatment variables (diagnosed only) | DIQ050 is asked only if diagnosed; DIQ070 is also asked of borderline/prediabetes people; DIQ070 = 9 (4) | (a) `insulin`, `pills`, `any_medication` defined **only for diagnosed = 1**, missing otherwise; don't know → missing | (a): treatment is only meaningful among the diagnosed | new variables || (a) approved by student, 2026-12-08 |
| 17 | Create `hba1c_controlled` (diagnosed only) | ADA treatment goal HbA1c < 7% | (a) 1 if HbA1c < 7 among diagnosed, else 0; missing if not diagnosed | (a): an outcome of treatment for the treatment sub-questions | new variable || (a) approved by student, 2026-12-08 |
| 18 | Create `possible_undiagnosed` | ADA diagnostic threshold HbA1c ≥ 6.5% | (a) 1 if not diagnosed and HbA1c ≥ 6.5; (b) don't create | (a): it is the group the screening decision is about (descriptive only; never a predictor) | new variable || (a) approved by student, 2026-12-08 |
| 19 | Columns to keep | 107 columns joined | (a) keep only the ~20 project variables + weights/design (WTPH2YR, SDMVPSU, SDMVSTRA); (b) keep all | (a): the processed file holds only what the analysis uses; raw files keep everything | 107 → ~22 columns || (a) approved by student, 2026-12-08 |

**Not used:** DIQ160 (prediabetes) is known only after a test, so it would leak into the predictive model. MCQ_L is no longer needed, because family history was dropped by CDC.

**Row accounting if every recommendation is accepted:** 11,933 → 7,809 (ages 20+) → 5,767 (has HbA1c) → 5,767 (no further rows removed).
