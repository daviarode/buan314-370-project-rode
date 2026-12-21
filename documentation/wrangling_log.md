# Wrangling log

Written by `scripts/03_clean.R` (rewritten on every run). One row per step of the approved cleaning plan; for value-level recodes rows before = rows after.

| Step | What changed | Why | Rows before | Rows after | Script |
|---|---|---|---|---|---|
| 1 | Left-joined DIQ_L, GHB_L, BMX_L, HIQ_L, HUQ_L onto DEMO_L by SEQN (all 1:1): 11,933 rows x 73 columns; no row lost or duplicated. | (a): no row is lost or duplicated by the join itself | 11,933 | 11,933 | 03_clean.R |
| 2 | Kept RIDAGEYR >= 20; dropped 4,124 rows aged under 20. | (a): adult diabetes is the scope, and education is defined only for 20+ | 11,933 | 7,809 | 03_clean.R |
| 3 | Kept non-missing LBXGH (HbA1c); dropped 2,042 adults with no lab result. | (a): both targets and every model must use the same people, and the descriptive results should match the modeled rows | 7,809 | 5,767 | 03_clean.R |
| 4 | Created borderline = 1 where DIQ010 = 3 (else 0): 213 values = 1. Borderline people are coded not diagnosed in step 15; no rows dropped. | (a): the target is "told you **have** diabetes," and borderline is not that; this keeps all 5,767 rows | 5,767 | 5,767 | 03_clean.R |
| 5 | Kept rows with missing INDFMPIR; numeric ratio left NA (738 values); they get income_band = "Not reported" in step 7. | (a): dropping would lose 1 in 8 people, and non-response may itself differ by group (shown in the EDA) | 5,767 | 5,767 | 03_clean.R |
| 6 | No change: INDFMPIR kept as recorded (1288 values at the 5.0 top code, 47 at 0). | (a): CDC defines 5.0 as "5 or more"; bands are unaffected | 5,767 | 5,767 | 03_clean.R |
| 7 | Created income_band from INDFMPIR (<1.3 / 1.3 to <3.5 / >=3.5 / NA = Not reported): Below 1.3 = 1081, 1.3 to under 3.5 = 1899, 3.5 and above = 2049, Not reported = 738. | (a): 1.3 and 3.5 are standard program-eligibility cut points, so the bands mean something; every band has ≥ 1,000 people | 5,767 | 5,767 | 03_clean.R |
| 8 | HUQ030 -> usual_place_of_care: 1 or 3 = Yes (34 values of code 3 recoded to Yes), 2 = No, 7 (Refused) -> NA (1 value). | (a): "more than one place" still has a usual place of care | 5,767 | 5,767 | 03_clean.R |
| 9 | HIQ011 -> insured: 1 = Yes, 2 = No; 9 (Don't know, 7 values) and 7 (Refused, 2 values) -> NA: 9 values in total (student-approved correction to the plan row). | (a) | 5,767 | 5,767 | 03_clean.R |
| 10 | Kept rows with missing BMXBMI; BMI left NA (81 values). | (a): only the HbA1c/diagnosis model would leave them out, and that is reported | 5,767 | 5,767 | 03_clean.R |
| 11 | No change: BMI kept as measured (1 value below 12: 11.1, SEQN 141941). | (a): a measured value just below an arbitrary screen; no evidence of error | 5,767 | 5,767 | 03_clean.R |
| 12 | No change: age kept as recorded (321 values equal 80, meaning 80 or older). | (a): CDC codes 80 as "80 or older" | 5,767 | 5,767 | 03_clean.R |
| 13 | DMDEDUC2 code 9 (Don't know) -> NA in education (2 values). | (a) | 5,767 | 5,767 | 03_clean.R |
| 14 | Converted numeric codes to factors with CDC labels in code order: sex (RIAGENDR), race_ethnicity (RIDRETH3, 6 groups), education (DMDEDUC2), insured (HIQ011), usual_place_of_care (HUQ030), income_band (step 7). DIQ010/DIQ050/DIQ070 became 0/1 indicators in steps 15-16; SDMVPSU kept as its numeric design code. Type change only; no values changed. | (a): required for correct tables and plots | 5,767 | 5,767 | 03_clean.R |
| 15 | Created diagnosed from DIQ010: 1 = Yes (819 values), 0 = No or Borderline (4948 values). | (a) | 5,767 | 5,767 | 03_clean.R |
| 16 | Created insulin (DIQ050), pills (DIQ070), any_medication (1 if insulin or pills = 1; 0 if both 0; NA otherwise), defined only where diagnosed = 1. Don't know (DIQ070 = 9, 4 values in the frame, matching the plan) -> NA: 3 among diagnosed, 1 among not diagnosed. Also set to NA for not-diagnosed people who answered: 0 DIQ050 and 903 DIQ070 answers. | (a): treatment is only meaningful among the diagnosed | 5,767 | 5,767 | 03_clean.R |
| 17 | Created hba1c_controlled = 1 if HbA1c < 7 among diagnosed (397 values), 0 if >= 7 (422 values), NA if not diagnosed (4948 values). | (a): an outcome of treatment for the treatment sub-questions | 5,767 | 5,767 | 03_clean.R |
| 18 | Created possible_undiagnosed = 1 if diagnosed = 0 and HbA1c >= 6.5 (152 values = 1), else 0. | (a): it is the group the screening decision is about (descriptive only; never a predictor) | 5,767 | 5,767 | 03_clean.R |
| 19 | Kept 21 project columns (renamed to snake_case) out of 73 in the joined file; dropped the rest. | (a): the processed file holds only what the analysis uses; raw files keep everything | 5,767 | 5,767 | 03_clean.R |

Web page data (09_export_html_data.R): no rows dropped and the processed file is unchanged. For three scatter plots on the page only, BMI is rounded to 0.5, predicted HbA1c to 0.05 and errors to 0.1, and people with the same values share a dot with a count (5,686 adults in 1,800, 1,081 and 1,089 dots).
