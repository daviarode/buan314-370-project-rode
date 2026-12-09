# Model results (numbers only)

Written by `scripts/07_models.R`. Source: `data/processed/nhanes_diabetes_adults.rds`. OLS via `lm()`, all rows with complete predictor values (N = 5,686), no split, no selection, no transformations. Reference categories: income band = 3.5 and above; race/ethnicity = Non-Hispanic White. Unrounded values are in the CSV files in `output/tables/`; this file shows 4 decimals unless stated.

## Fitted equations (3 decimals; also in `output/tables/model_equations.txt`)

```
Model 1 (OLS, N = 5686)
Predicted HbA1c (%) = 3.749
    + 0.018 x [Age (per year)]
    + 0.029 x [BMI (per kg/m2)]
    + 0.230 x [Income band: Below 1.3 (vs 3.5 and above)]
    + 0.151 x [Income band: 1.3 to under 3.5 (vs 3.5 and above)]
    + 0.122 x [Income band: Not reported (vs 3.5 and above)]
    + 0.406 x [Race/ethnicity: Mexican American (vs Non-Hispanic White)]
    + 0.212 x [Race/ethnicity: Other Hispanic (vs Non-Hispanic White)]
    + 0.306 x [Race/ethnicity: Non-Hispanic Black (vs Non-Hispanic White)]
    + 0.325 x [Race/ethnicity: Non-Hispanic Asian (vs Non-Hispanic White)]
    + 0.242 x [Race/ethnicity: Other Race - Including Multi-Racial (vs Non-Hispanic White)]

Model 2 (linear probability model, N = 5686)
Predicted probability of a diabetes diagnosis = -0.417
    + 0.005 x [Age (per year)]
    + 0.008 x [BMI (per kg/m2)]
    + 0.069 x [Income band: Below 1.3 (vs 3.5 and above)]
    + 0.038 x [Income band: 1.3 to under 3.5 (vs 3.5 and above)]
    + 0.030 x [Income band: Not reported (vs 3.5 and above)]
    + 0.068 x [Race/ethnicity: Mexican American (vs Non-Hispanic White)]
    + 0.047 x [Race/ethnicity: Other Hispanic (vs Non-Hispanic White)]
    + 0.065 x [Race/ethnicity: Non-Hispanic Black (vs Non-Hispanic White)]
    + 0.058 x [Race/ethnicity: Non-Hispanic Asian (vs Non-Hispanic White)]
    + 0.064 x [Race/ethnicity: Other Race - Including Multi-Racial (vs Non-Hispanic White)]
```

## Model 1 estimates (outcome: HbA1c, %)

File: `output/tables/model1_estimates.csv`

| Term | Estimate | Std. error | t | p-value | 95% CI low | 95% CI high |
|---|---|---|---|---|---|---|
| Intercept | 3.7486 | 0.0772 | 48.5258 | 0.0000 | 3.5971 | 3.9000 |
| Age (per year) | 0.0177 | 0.0008 | 21.4537 | 0.0000 | 0.0161 | 0.0193 |
| BMI (per kg/m2) | 0.0287 | 0.0019 | 14.8949 | 0.0000 | 0.0250 | 0.0325 |
| Income band: Below 1.3 (vs 3.5 and above) | 0.2296 | 0.0411 | 5.5809 | 0.0000 | 0.1490 | 0.3103 |
| Income band: 1.3 to under 3.5 (vs 3.5 and above) | 0.1511 | 0.0338 | 4.4691 | 0.0000 | 0.0848 | 0.2174 |
| Income band: Not reported (vs 3.5 and above) | 0.1221 | 0.0457 | 2.6729 | 0.0075 | 0.0325 | 0.2116 |
| Race/ethnicity: Mexican American (vs Non-Hispanic White) | 0.4057 | 0.0573 | 7.0758 | 0.0000 | 0.2933 | 0.5181 |
| Race/ethnicity: Other Hispanic (vs Non-Hispanic White) | 0.2118 | 0.0478 | 4.4271 | 0.0000 | 0.1180 | 0.3056 |
| Race/ethnicity: Non-Hispanic Black (vs Non-Hispanic White) | 0.3060 | 0.0456 | 6.7139 | 0.0000 | 0.2167 | 0.3954 |
| Race/ethnicity: Non-Hispanic Asian (vs Non-Hispanic White) | 0.3246 | 0.0627 | 5.1794 | 0.0000 | 0.2017 | 0.4474 |
| Race/ethnicity: Other Race - Including Multi-Racial (vs Non-Hispanic White) | 0.2420 | 0.0581 | 4.1670 | 0.0000 | 0.1282 | 0.3559 |

## Model 2 estimates (outcome: diagnosed, 0/1)

File: `output/tables/model2_estimates.csv`

| Term | Estimate | Std. error | t | p-value | 95% CI low | 95% CI high |
|---|---|---|---|---|---|---|
| Intercept | -0.4172 | 0.0246 | -16.9880 | 0.0000 | -0.4653 | -0.3690 |
| Age (per year) | 0.0048 | 0.0003 | 18.3326 | 0.0000 | 0.0043 | 0.0053 |
| BMI (per kg/m2) | 0.0082 | 0.0006 | 13.3697 | 0.0000 | 0.0070 | 0.0094 |
| Income band: Below 1.3 (vs 3.5 and above) | 0.0691 | 0.0131 | 5.2798 | 0.0000 | 0.0434 | 0.0947 |
| Income band: 1.3 to under 3.5 (vs 3.5 and above) | 0.0379 | 0.0107 | 3.5292 | 0.0004 | 0.0169 | 0.0590 |
| Income band: Not reported (vs 3.5 and above) | 0.0297 | 0.0145 | 2.0476 | 0.0406 | 0.0013 | 0.0582 |
| Race/ethnicity: Mexican American (vs Non-Hispanic White) | 0.0679 | 0.0182 | 3.7250 | 0.0002 | 0.0322 | 0.1036 |
| Race/ethnicity: Other Hispanic (vs Non-Hispanic White) | 0.0465 | 0.0152 | 3.0593 | 0.0022 | 0.0167 | 0.0763 |
| Race/ethnicity: Non-Hispanic Black (vs Non-Hispanic White) | 0.0654 | 0.0145 | 4.5116 | 0.0000 | 0.0370 | 0.0938 |
| Race/ethnicity: Non-Hispanic Asian (vs Non-Hispanic White) | 0.0579 | 0.0199 | 2.9074 | 0.0037 | 0.0189 | 0.0970 |
| Race/ethnicity: Other Race - Including Multi-Racial (vs Non-Hispanic White) | 0.0640 | 0.0185 | 3.4683 | 0.0005 | 0.0278 | 0.1002 |

## Fit

File: `output/tables/model_fit.csv`

| Measure | M1: HbA1c | M2: diagnosed (LPM) |
|---|---|---|
| Rows in processed data | 5767 | 5767 |
| Rows used | 5686 | 5686 |
| Rows left out (missing value) | 81 | 81 |
| Variable causing the missing rows | bmi (81) | bmi (81) |
| R-squared | 0.1251 | 0.0938 |
| Adjusted R-squared | 0.1235 | 0.0922 |
| RMSE (HbA1c percentage points) | 1.0401 | n/a |

### Model 2 predicted probabilities

| Measure | Value |
|---|---|
| Minimum predicted probability | -0.1758 |
| Maximum predicted probability | 0.5471 |
| Predictions below 0 (count; share of rows used) | 656; 11.54% |
| Predictions above 1 (count; share of rows used) | 0; 0.00% |
| Mean predicted probability | 0.1403447063 |
| Share of rows with diagnosed = 1 | 0.1403447063 |
| Difference (mean predicted minus share yes) | 0.00e+00 |

### Out-of-range predictions (Model 2)

| Check | Count | Share of rows used |
|---|---|---|
| M2 predictions below 0 | 656 | 11.54% |
| M2 predictions above 1 | 0 | 0.00% |
| M2 predictions outside [0, 1] | 656 | 11.54% |

## Model 2 classification at cutoff 0.5

File: `output/tables/model2_classification.csv`

| Actual | Predicted no (< 0.5) | Predicted yes (>= 0.5) | Total |
|---|---|---|---|
| No | 4887 | 1 | 4888 |
| Yes | 797 | 1 | 798 |

| Measure | Value |
|---|---|
| Share classified correctly (cutoff 0.5) | 0.8597 (4888 of 5686) |
| Share correct always guessing the majority category (no) | 0.8597 (4888 of 5686) |

## Scenario predictions

File: `output/tables/model_scenarios.csv`. Observed range is taken from the rows used.

| Variable | Min | Max |
|---|---|---|
| age_years | 20.0 | 80.0 |
| bmi | 11.1 | 74.8 |

| Case | Age | BMI | Income band | Race/ethnicity | Pred. HbA1c (%) | Pred. probability | Income band rows | Race group rows | Range flag |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 55 | 32 | Below 1.3 | Non-Hispanic Black | 6.178 | 0.244 | 1055 | 660 | none (all predictor values inside observed range) |
| 2 | 55 | 32 | 3.5 and above | Non-Hispanic White | 5.642 | 0.110 | 2029 | 3389 | none (all predictor values inside observed range) |
| 3 | 35 | 24 | 1.3 to under 3.5 | Mexican American | 5.615 | 0.054 | 1876 | 384 | none (all predictor values inside observed range) |

## Hand check (3 sampled rows, `set.seed(314)`; indices sampled from the rows used)

File: `output/tables/model_handcheck.csv`

| Sample | Row in data | Model | Age | BMI | Income band | Race | Terms (coefficient x value) | Sum by hand | lm() prediction | Actual | Match within 1e-8? |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | 1423 | M1 | 59 | 35.5000 | 1.3 to under 3.5 | Non-Hispanic White | 3.748579*1 + 0.017713*59 + 0.028740*35.5 + 0.151111*1 | 5.96503910 | 5.96503910 | 5.7 | yes |
| 1 | 1423 | M2 | 59 | 35.5000 | 1.3 to under 3.5 | Non-Hispanic White | -0.417160*1 + 0.004812*59 + 0.008201*35.5 + 0.037933*1 | 0.19577261 | 0.19577261 | 0 | yes |
| 2 | 1093 | M1 | 55 | 32.5000 | 3.5 and above | Non-Hispanic White | 3.748579*1 + 0.017713*55 + 0.028740*32.5 | 5.65685531 | 5.65685531 | 5.6 | yes |
| 2 | 1093 | M2 | 55 | 32.5000 | 3.5 and above | Non-Hispanic White | -0.417160*1 + 0.004812*55 + 0.008201*32.5 | 0.11399140 | 0.11399140 | 0 | yes |
| 3 | 5147 | M1 | 42 | 23.4000 | 1.3 to under 3.5 | Non-Hispanic White | 3.748579*1 + 0.017713*42 + 0.028740*23.4 + 0.151111*1 | 5.31615989 | 5.31615989 | 4.9 | yes |
| 3 | 5147 | M2 | 42 | 23.4000 | 1.3 to under 3.5 | Non-Hispanic White | -0.417160*1 + 0.004812*42 + 0.008201*23.4 + 0.037933*1 | 0.01475006 | 0.01475006 | 0 | yes |

## Expected vs observed sign: Model 1 (HbA1c)

| Predictor | Expected | Observed sign | Matches? |
|---|---|---|---|
| Age (per year) | + | + | yes |
| BMI (per kg/m2) | + | + | yes |
| Income: Below 1.3 vs 3.5 and above | + | + | yes |
| Income: 1.3 to under 3.5 vs 3.5 and above | + | + | yes |
| Income: Not reported vs 3.5 and above | none stated | + | n/a (no expectation recorded) |
| Race/ethnicity: Mexican American vs Non-Hispanic White | + | + | yes |
| Race/ethnicity: Other Hispanic vs Non-Hispanic White | + | + | yes |
| Race/ethnicity: Non-Hispanic Black vs Non-Hispanic White | + | + | yes |
| Race/ethnicity: Non-Hispanic Asian vs Non-Hispanic White | + | + | yes |
| Race/ethnicity: Other Race - Including Multi-Racial vs Non-Hispanic White | + | + | yes |

## Expected vs observed sign: Model 2 (diagnosed)

| Predictor | Expected | Observed sign | Matches? |
|---|---|---|---|
| Age (per year) | + | + | yes |
| BMI (per kg/m2) | + | + | yes |
| Income: Below 1.3 vs 3.5 and above | + | + | yes |
| Income: 1.3 to under 3.5 vs 3.5 and above | + | + | yes |
| Income: Not reported vs 3.5 and above | none stated | + | n/a (no expectation recorded) |
| Race/ethnicity: Mexican American vs Non-Hispanic White | + | + | yes |
| Race/ethnicity: Other Hispanic vs Non-Hispanic White | + | + | yes |
| Race/ethnicity: Non-Hispanic Black vs Non-Hispanic White | + | + | yes |
| Race/ethnicity: Non-Hispanic Asian vs Non-Hispanic White | + | + | yes |
| Race/ethnicity: Other Race - Including Multi-Racial vs Non-Hispanic White | + | + | yes |

Expected signs are from `documentation/model_plan.md` (recorded before fitting). Observed sign is the sign of the estimate.

