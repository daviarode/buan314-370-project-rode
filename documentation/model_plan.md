# Model plan (Prompt 8.1), decided 2026-12-08 before any model was fitted

**Moment of prediction:** outreach planning, before any lab test, so only information known without a blood draw is used. Leakage exclusions: HbA1c is not a predictor of diagnosis, diagnosis is not a predictor of HbA1c, and treatment and prediabetes variables are not used, because they are known only after a diagnosis or test.

**Method (course rule):** ordinary least squares on all rows of the processed data. The yes/no target uses a linear probability model. No split, no automatic variable selection, no transformations.

## Predictors (chosen by the student; the same set for both models)
| Predictor | Type | Evidence (from `output/tables`) | Student's expected direction (recorded before fitting) |
|---|---|---|---|
| Age (years) | numeric | r = 0.24 with HbA1c, 0.22 with diagnosed (n = 5,767) | Older → higher HbA1c and a higher chance of being diagnosed |
| BMI (kg/m²) | numeric | r = 0.19 / 0.18 (n = 5,686) | Higher BMI → higher HbA1c and a higher chance of being diagnosed |
| Income band | categorical (reference: 3.5 and above) | diagnosed 18.5% / 15.8% / 10.2% / 14.8% (not reported) | Lower-income bands → higher than the top band, with the others held fixed |
| Race/ethnicity | categorical (reference: Non-Hispanic White, the largest group) | diagnosed 12.1%–19.8% | Other groups higher than Non-Hispanic White, with the others held fixed |

Left out by the student: sex (r ≈ −0.04 / −0.03), insurance and usual place of care (these relate to being *tested* more than to HbA1c), and the numeric income ratio (it would drop the 738 people with no income reported).

Reference categories were chosen by the assistant (the highest income band, and the largest race/ethnicity group) so that every slope reads as a gap from a clear baseline.

**Rows used:** 5,686. The 81 rows with no BMI are left out of both models; this is reported in the results.

**No pair of predictors is correlated above 0.8.** The largest is age–BMI at |r| = 0.01, and income band and race enter as group indicators.

## Scenario cases (Prompt 8.4), proposed by the assistant for the student to confirm or change
1. A 55-year-old, BMI 32, income below 1.3, Non-Hispanic Black.
2. A 55-year-old, BMI 32, income 3.5 and above, Non-Hispanic White.
3. A 35-year-old, BMI 24, income 1.3 to under 3.5, Mexican American.
