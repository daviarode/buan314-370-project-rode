# Proposal

## Three business problem statements (student's own words)

_Final version, written by the student on 2026-12-20 (spelling and grammar fixes only, listed in `spelling_fixes.md`). It replaces draft 1; the Prompt 1.4 critique of draft 1 is in `statement_critique.md`. The working definitions used by the analysis (targets, row, moment of prediction) are the student's interview choices, listed in `statement_factsheet.md`._

### Descriptive
For the health director, this compares diagnosis and treatment rates across income, race/ethnicity, and insurance, for adults in the US that are 20 or older. This study is built to give guidance for the health director to see which groups are more likely to be diagnosed with diabetes based on their socioeconomic factors in order to better budget for screenings.

### Predictive
We are predicting two things before any lab test: HbA1c and diagnosis. HbA1c is recorded as a number and is the typical factor when deciding whether an individual has diabetes, for adults in the US that are 20 or older. The second prediction is diagnosis, measured in yes or no. We will predict the likelihood of whether or not an individual receives a diagnosis. These things will be predicted based on age, BMI, income, and race/ethnicity and could be used for the health director to predict which groups to help.

### Prescriptive
For the director, create new policies and optimize them based on socioeconomic factors to create more access for low-income individuals; scope is adults in the director’s county. The goal is to increase the number of undiagnosed people found and help provide means to get them treated. Reallocation of limited budget to decide where more screening should occur or how to help people get more coverage.

## Five-part check

_Built by the assistant as course Prompt 1.3 asks: each cell quotes the student's statements, The survey dates, August 2021 to August 2023, were added with the student's approval._

| Part | Descriptive | Predictive | Prescriptive |
|---|---|---|---|
| Decision-maker | "For the health director" | "the health director" | "For the director" |
| Decision or need | "to see which groups are more likely to be diagnosed with diabetes based on their socioeconomic factors" | "to predict which groups to help" | "to decide where more screening should occur or how to help people get more coverage" |
| Outcome measure (units) | "diagnosis and treatment rates" | "HbA1c is recorded as a number"; "diagnosis, measured in yes or no" | "the number of undiagnosed people found" |
| Scope (row, population, place, period) | "adults in the US that are 20 or older"; August 2021 to August 2023 | "adults in the US that are 20 or older"; "before any lab test"; August 2021 to August 2023 | "adults in the director’s county" (no period stated) |
| Value | "in order to better budget for screenings" | "could be used for the health director to predict which groups to help" | "help provide means to get them treated" |

## Viability scorecard

_Evidence assembled by the assistant (Opus) from `data_provenance.md`, `data_inspection.md` and `correlation_screen.md` on 2026-12-08. Ratings are proposals; the decision below is the student's._

| Criterion | Proposed rating | Evidence | Resolution (if concern) |
|---|---|---|---|
| Access | pass | All 14 CDC files return HTTP 200 with no login or click-through; downloaded by `scripts/01_download.R` on 2026-12-08 | |
| License | pass (was "concern" until 2026-12-20) | CDC's NHANES citation page: "Generally, data and materials produced by Federal agencies are in the public domain and may be reproduced without permission." (https://wwwn.cdc.gov/nchs/nhanes/NhanesCitation.aspx). Use terms: NCHS Data User Agreement | Settled 2026-12-20; details in `data_provenance.md` |
| Relevance | pass | Has diagnosed diabetes (DIQ010), HbA1c % (LBXGH), income-to-poverty ratio (INDFMPIR), race/ethnicity (RIDRETH3), insurance (HIQ011), routine place of care (HUQ030), insulin and pills (DIQ050, DIQ070), age, sex, BMI | Family history (MCQ300C) was dropped from this cycle by CDC, so it is out of scope |
| Granularity | pass | One row = one person (SEQN unique in all 7 files; 1:1 joins) | |
| Size | pass | 5,767 adults aged 20+ with an HbA1c result (11,933 people in DEMO_L) | |
| Variable mix | pass | Numeric: age, BMI, income-to-poverty ratio, HbA1c. Categorical: race/ethnicity (6 groups), sex, insurance, routine place of care, education. Two-category target: DIQ010 yes/no (213 "borderline" answers need a cleaning decision) | |
| Correlation | pass | HbA1c: age r = 0.24 (N = 5,767), BMI r = 0.19. Diagnosed: age r = 0.23 (N = 5,554), BMI r = 0.19, income-to-poverty r = −0.11. Stronger correlates (pills, insulin, prediabetes) are known only after diagnosis, so they are excluded as predictors | |
| Documentation | pass | CDC codebook (.htm) for every file, saved in `data/raw/` | |
| Provenance | pass | Collected and published by CDC/NCHS (NHANES Aug 2021–Aug 2023, files published Sept 2024); direct download from the original publisher; SHA-256 recorded | Version number not given by CDC ("initial release"); CDC's suggested citation recorded 2026-12-20 |
| Privacy and ethics | pass | Public-use, de-identified files; only identifier is SEQN; agreement forbids re-identification attempts | |
| Room to grow | concern | Screening allocation (the prescriptive lever) is not in the data | Would need county screening costs and capacity plus local prevalence (e.g. CDC PLACES county estimates); stated as further data needed in Next Steps |

**Assistant's summary recommendation:** go. No fails; the license concern was settled on 2026-12-20 and the other has a stated resolution. Open cleaning decision: how to treat the 213 "borderline" answers to DIQ010.

**Decision (student):** GO, recorded 2026-12-08 (student selected "Go on NHANES").
