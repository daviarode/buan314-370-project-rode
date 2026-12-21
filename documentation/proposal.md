# Proposal

## Three business problem statements (student's own words)

_Draft 1 (student's words, verbatim), to be replaced. On 2026-12-20 the student reported that the instructor clarified the rule: a few sentences are needed for each statement, not the bare minimum. The student is rewriting all three. The Prompt 1.4 critique of draft 1 is in `statement_critique.md`. The working definitions used by the analysis (targets, row, moment of prediction) are the student's interview choices, listed in `statement_factsheet.md`._

### Descriptive
correlation between diabetes diagnosis rates and treatments with socioeconomic factors.

### Predictive
trying to forecast whether or not a person will have diabetes and get diagnosed and receive treatment based on those factors.

### Prescriptive
better health insurance policies and optimize that based on socioeconomic factors

## Five-part check

| Part | Descriptive | Predictive | Prescriptive |
|---|---|---|---|
| Decision-maker | | | |
| Decision or need | | | |
| Outcome measure (units) | | | |
| Scope (row, population, place, period) | | | |
| Value | | | |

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
