# Report draft: your writing file

**How to use this file**
- Write your text under each **✍️ YOUR TEXT** line, replacing the line. Leave everything else in place. When you're done, the assistant typesets your words into LaTeX exactly as written (course Prompt 10.1), places the figures and tables, and checks every number against its source file (Prompt 10.2).
- The **Facts** lists below are copied from the output files. Each fact names the file it comes from. Use them; you don't have to use all of them. Don't type a number that isn't in a source file. If you need one that isn't listed, ask and it will be computed.
- The **Questions to answer** are prompts, not sentences to copy. The course grades whether the interpretation is yours. Write in plain words for a public health director, not a statistician.
- **Target length:** 10–14 pages before the references and appendices. Roughly: the executive summary ½ page, sections 1–3 about 2 pages together, section 4 about 4–5 pages with figures, section 5 about 3 pages, sections 6–8 about 2 pages.
- **Words to avoid:** "causes", "leads to", "because of", "drives", "results in". These data show *association*. Prefer "is higher among", "goes with", "is associated with".

---

## What good writing looks like: an example on a different topic

This is an invented bike-share case from the course handout. It isn't about your data. It only shows the pattern each figure paragraph and each slope sentence should follow.

> **Figure paragraph pattern: the claim, the numbers with n, the comparison, and a caution.**
> Figure 3 shows that weekday stations near the university ran empty far more often than downtown stations. Stations within a mile of campus were empty in 31% of weekday morning hours (n = 2,140 station-hours), compared with 9% downtown (n = 3,005). The gap shrinks on weekends to 12% vs 8%. The chart covers a single year, so it cannot show whether the gap is growing.

> **Slope sentence pattern: the change in the target, in its units, for a one-unit change in the predictor, holding the others fixed, as an association.**
> Holding temperature and day of week fixed, each additional millimeter of rain is associated with 4.2 fewer rides per station per day.
> *(For a yes/no target, use percentage points: "a slope of 0.03 is three percentage points".)*

---

## Title page

- **Facts and placeholders:**
  - Course: BUAN 314, Dr. Levkoff, Fall 2026
  - Repository: https://github.com/daviarode/buan314-370-project-rode
  - Interactive report: (address added once GitHub Pages is on)
  - Recording: (your link)
- ✍️ **YOUR TEXT:** report title, your name, date

---

## Executive summary (at most 250 words)

- **Course asks for:** the problem, the data, your **three main findings with numbers**, what the models can and cannot predict, and what you recommend.
- **Write this last.** Choose your three findings after you've written sections 4–6.
- ✍️ **YOUR TEXT:**

---

## 1. Business problem

- **Course asks for:** the setting and the decision-maker; all three problem statements; which two the report takes up (descriptive and predictive).
- **Facts** (`documentation/proposal.md`):
  - Decision-maker: a county public health director.
  - Your three statements, verbatim:
    - **Descriptive:** "correlation between diabetes diagnosis rates and treatments with socioeconomic factors."
    - **Predictive:** "trying to forecast whether or not a person will have diabetes and get diagnosed and receive treatment based on those factors."
    - **Prescriptive:** "better health insurance policies and optimize that based on socioeconomic factors"
  - Working definitions used by the analysis:
    - Numeric target: HbA1c %.
    - Yes/no target: ever told by a doctor you have diabetes.
    - Moment of prediction: before any lab test, for outreach planning.
- **Questions to answer:**
  - Why would a county health director care?
  - What decision could these results inform?
- ✍️ **YOUR TEXT:**

---

## 2. Data

- **Course asks for:** source and provenance in a paragraph; what one row is; size and coverage; a short table of the key variables. The assistant builds the table from the codebook.
- **Facts** (`documentation/data_provenance.md`, `codebook.md`, `wrangling_log.md`):
  - **Source:** CDC National Center for Health Statistics, NHANES, August 2021 – August 2023 cycle, used under the NCHS Data User Agreement.
  - **Files:** six, joined one-to-one on the person ID: demographics, diabetes questionnaire, HbA1c lab, body measures, health insurance, health care use. (A seventh, medical conditions, was downloaded but not used.)
  - **Coverage (CDC's words):** the "U.S. civilian noninstitutionalized population".
  - **One row** = one person.
  - **Size:** 11,933 people in the raw files; 5,767 adults in the analysis file, with 21 columns.
  - **Key variables:** age, sex, race/ethnicity (6 groups), income-to-poverty ratio and band, BMI, insurance, usual place of care, diagnosed, HbA1c %, medication, HbA1c under 7%.
  - **Survey weights:** CDC says its sample weights should be used for all analyses of this cycle. CDC also says this cycle did *not* oversample by race, Hispanic origin or income, so some groups are smaller than in past cycles (`data/raw/DEMO_L.htm`). The weighted share diagnosed is 11.7%, against 14.2% unweighted (`output/tables/edaW_weighted_vs_unweighted.csv`). The figures and models are unweighted.
- **Questions to answer:** Who does the survey cover? Check the CDC description in `data_provenance.md`.
- ✍️ **YOUR TEXT:**

---

## 3. Preparing the data

- **Course asks for:** the cleaning decisions that matter, each with its reason and its effect on the row count.
- **Facts** (`documentation/wrangling_log.md`; the full log goes in Appendix B):

| Decision | Rows before → after |
|---|---|
| Kept adults aged 20 and older (dropped 4,124) | 11,933 → 7,809 |
| Kept people with an HbA1c lab result (dropped 2,042) | 7,809 → 5,767 |
| Borderline (213 people) counted as not diagnosed | no change |
| No income reported (738 people) kept as their own "Not reported" group | no change |
| BMI missing (81) kept as missing; the models leave these 81 out | no change; models use 5,686 |
| "More than one usual place of care" (34) counted as yes | no change |
| Refused or don't know on insurance (9) set to missing | no change |

- **Questions to answer:**
  - Why these two drops?
  - Which single decision could most change your findings? The course asks this; the borderline choice and the missing-income choice are candidates.
- ✍️ **YOUR TEXT:**

---

## 4. Exploratory analysis

- **Course asks for:** organization by sub-question, not by chart type. Every figure is numbered, captioned, mentioned in the text, and followed by what it shows, with numbers. The section ends with the correlation matrix.
- **Source of the numbers:** `documentation/eda_results.md`, and the tables named under each figure.

### 4.1 How is HbA1c distributed? (Figure: `fig01_hba1c_hist`)
- **Facts:**
  - Mean 5.79%, median 5.5%, middle half 5.2–5.9%, range 3.2–17.1 (n = 5,767).
  - 6.5% or higher: 721 of 5,767 (12.5%).
  - 5.7% or higher: 2,299 (39.9%).
- **Question:** What does the shape tell the director?
- ✍️ **YOUR TEXT:**

### 4.2 Does diagnosis differ by income? (Figure: `fig03_diag_by_income`)
- **Facts** (`eda03`):

| Income band | % diagnosed | n |
|---|---|---|
| Below 1.3 | 18.5% | 1,081 |
| 1.3 to under 3.5 | 15.8% | 1,899 |
| 3.5 and above | 10.2% | 2,049 |
| Not reported | 14.8% | 738 |

- ✍️ **YOUR TEXT:**

### 4.3 Does diagnosis differ by race/ethnicity, and does the income pattern hold within each group? (Figure: `fig05_diag_income_by_race`)
- **Facts** (`eda04`, `eda05`):
  - Overall: Non-Hispanic Asian 12.1% (n = 315), Non-Hispanic White 12.3% (3,427), Other Hispanic 15.1% (588), Mexican American 17.2% (389), Other/Multi-racial 18.4% (365), Non-Hispanic Black 19.8% (683).
  - The lowest-minus-highest income gap ranges from −0.8 points (Non-Hispanic Black) to 18.5 points (Non-Hispanic Asian).
  - Smallest cell: n = 39.
- **Question:** Does income tell the same story in every group?
- ✍️ **YOUR TEXT:**

### 4.4 Is the income gap just age? (Figure: `fig06_diag_age_by_income`)
- **Facts** (`eda06`):
  - Diagnosed share rises from 2.0% at ages 20–29 to 22.1% at 70–79.
  - At 20–29 the bands range from 0.6% to 3.9%; at 80+, from 12.5% to 34.0%.
  - Smallest cell: n = 50.
- ✍️ **YOUR TEXT:**

### 4.5 How do HbA1c, BMI and diagnosis relate? (Figure: `fig07_hba1c_vs_bmi`)
- **Facts** (`eda07`):
  - r(HbA1c, BMI) = 0.19 (n = 5,686).
  - Mean HbA1c rises from 5.54% at normal BMI (n = 1,434) to 6.23% at BMI 40+ (n = 528).
  - Median HbA1c: 7.0% among diagnosed, 5.5% among not diagnosed.
- ✍️ **YOUR TEXT:**

### 4.6 Does HbA1c differ by race/ethnicity? (Figure: `fig08_hba1c_by_race`)
- **Facts** (`eda08`):
  - Medians range from 5.5% (Non-Hispanic White) to 5.7% (Non-Hispanic Black).
  - Means range from 5.69% to 6.01%.
- ✍️ **YOUR TEXT:**

### 4.7 Treatment and control among the diagnosed (Figure: `fig10_control_by_group`)
- **Facts** (`eda09`, `eda10`), all among the 819 diagnosed:
  - **On any medication:** 81.0% for Below 1.3 (n = 200), 86.0% for 1.3–3.5 (300), 85.1% for 3.5+ (208); 85.5% insured (777) vs 74.4% uninsured (39).
  - **HbA1c under 7% (control):** 45.5% for Below 1.3 vs 51.0% for 3.5+; 49.3% insured (779) vs 33.3% uninsured (n = 39, close to the 30 minimum; say so).
- ✍️ **YOUR TEXT:**

### 4.8 Access and the possibly undiagnosed (no figure; a table if you want one)
- **Facts** (`eda11`, `eda12`):
  - **Diagnosed share by access:** 14.7% insured (n = 5,283) vs 8.2% uninsured (475); 15.3% with a usual place of care (5,128) vs 5.5% without (638).
  - **Possibly undiagnosed** (HbA1c 6.5%+ but never told): 152 people, 3.1% of the 4,948 not diagnosed. By income band: 3.3%, 4.6%, 1.7%, 2.9%.
- **Question:** Does lower diagnosis among the uninsured mean less diabetes, or less testing? What can and can't these data say?
- ✍️ **YOUR TEXT:**

### 4.9 Correlation matrix (Figure: `fig_corr_heatmap`)
- **Facts** (`eda14`), pairs with |r| ≥ 0.2:
  - HbA1c–diagnosed 0.62
  - insured–usual care 0.29
  - age–HbA1c 0.24
  - age–diagnosed 0.22
  - age–usual care 0.21
  - Pairwise n ranges from 4,960 to 5,767.
- ✍️ **YOUR TEXT:**

---

## 5. Predictive models

- **Course asks for, for each model:**
  - the target;
  - the predictors and why you chose them;
  - the fitted equation;
  - what each slope means, one sentence per slope;
  - fit;
  - predictions for the decision-maker's cases;
  - for the yes/no model, also the classification table and the share of predictions outside 0 to 1.
- **Rows:** both models use the same 5,686 rows (`documentation/model_results.md`).
- **Comparison groups:** income compared with "3.5 and above"; race compared with Non-Hispanic White.

### 5.1 Regression: HbA1c % (`output/tables/model1_estimates.csv`)

| Predictor | Slope (HbA1c points) | 95% CI |
|---|---|---|
| Age (per year) | 0.018 | 0.016 – 0.019 |
| BMI (per kg/m²) | 0.029 | 0.025 – 0.033 |
| Income Below 1.3 | 0.230 | 0.149 – 0.310 |
| Income 1.3 to under 3.5 | 0.151 | 0.085 – 0.217 |
| Income Not reported | 0.122 | 0.033 – 0.212 |
| Mexican American | 0.406 | 0.293 – 0.518 |
| Other Hispanic | 0.212 | 0.118 – 0.306 |
| Non-Hispanic Black | 0.306 | 0.217 – 0.395 |
| Non-Hispanic Asian | 0.325 | 0.202 – 0.447 |
| Other / Multi-racial | 0.242 | 0.128 – 0.356 |

- **Intercept:** 3.749.
- **Fit:** R² = 0.125; typical prediction error (RMSE) = 1.04 HbA1c points.
- **Figures:** `fig_m1_pred_vs_actual`, `fig_m1_resid_vs_pred`.
- **Questions to answer:**
  - Why these predictors? Your reason, and the moment of prediction.
  - Say each slope in one sentence, holding the others fixed.
  - Did each come out the direction you expected? All 9 did.
  - What does R² = 0.125 mean for the director?
- ✍️ **YOUR TEXT:**

### 5.2 Classification: diagnosed yes/no, linear probability model (`model2_estimates.csv`)

| Predictor | Slope (percentage points) |
|---|---|
| Age (per year) | +0.48 |
| BMI (per kg/m²) | +0.82 |
| Income Below 1.3 | +6.9 |
| Income 1.3 to under 3.5 | +3.8 |
| Income Not reported | +3.0 |
| Mexican American | +6.8 |
| Other Hispanic | +4.7 |
| Non-Hispanic Black | +6.5 |
| Non-Hispanic Asian | +5.8 |
| Other / Multi-racial | +6.4 |

- **Intercept:** −0.417. **R²:** 0.094.
- **Predictions out of range:** 656 of 5,686 (11.5%) are below 0; none are above 1. Range: −0.18 to 0.55.
- **Classification table, cutoff 0.5** (`model2_classification.csv`): of 798 actual yes, 1 predicted yes; of 4,888 actual no, 4,887 predicted no. Share correct 86.0%, the same as always guessing "no" (86.0%).
- **Figure:** `fig_m2_pred_prob_by_actual`.
- **Questions to answer:**
  - What does it mean that the model almost never predicts "yes" at 0.5?
  - Is the model still useful for *ranking* who to reach first, even if it is weak at a yes/no call? Answer only what you can support.
- ✍️ **YOUR TEXT:**

### 5.3 Scenario predictions (`model_scenarios.csv`; none reach beyond the data)

| Case | Predicted HbA1c | Predicted chance diagnosed |
|---|---|---|
| 1. 55 yrs, BMI 32, income Below 1.3, Non-Hispanic Black | 6.18% | 24.4% |
| 2. 55 yrs, BMI 32, income 3.5+, Non-Hispanic White | 5.64% | 11.0% |
| 3. 35 yrs, BMI 24, income 1.3–3.5, Mexican American | 5.62% | 5.4% |

- ✍️ **YOUR TEXT:**

---

## 6. Findings and recommendations

- **Course asks for:** the answer to your descriptive statement, what the models add, and what the director should do or look at next.
- **Question:** Which three findings matter most for the director? These become your executive summary.
- ✍️ **YOUR TEXT:**

---

## 7. Limitations

- **Course asks for:** coverage; who is missing; measurement; what description can't establish; and that each model was judged on the rows it was fitted to.
- **Facts you can draw on:**
  - Results are unweighted: 14.2% diagnosed vs 11.7% weighted.
  - One survey period, a snapshot.
  - "Diagnosed" is self-reported.
  - HbA1c is a single test.
  - 2,042 adults with no lab result were left out.
  - 738 people reported no income.
  - 81 people without a BMI are left out of the models.
  - Small groups: 39 uninsured diagnosed, 38 Non-Hispanic Asian diagnosed.
  - Fit was measured on the same rows the models were built on (no test set; the course rule).
  - Linear probability predictions below 0.
  - The confidence intervals in 5.1 come from ordinary regression and ignore the survey's weights and clustered design.
  - No oversampling by race, Hispanic origin or income in this cycle, so CDC warns of less precision for some groups.
- ✍️ **YOUR TEXT:**

---

## 8. Next steps

- **Course asks for:**
  - How the predictions could be tested and improved in BUAN 381.
  - The prescriptive statement again: the decision, the objective, the constraint, and what further data it would need.
- **Your prescriptive statement:** "better health insurance policies and optimize that based on socioeconomic factors". The course wants a decision, an objective and a constraint named here.
- ✍️ **YOUR TEXT:**

---

## References
- The assistant formats these.
- **Data citation:** CDC/NCHS, NHANES August 2021 – August 2023. The exact citation wording CDC requests is UNVERIFIED in `data_provenance.md`; check it before submission.
- ✍️ Add anything else you relied on.

## Appendices
- **A. Codebook** and **B. Wrangling log:** built automatically from `documentation/`.
- **C. AI-use statement:** the course requires this in your words. Name the assistant(s) you used, what you used them for, and how you checked their work. Facts you can draw on:
  - Claude Code: Opus as the lead, with Sonnet assistants for delegated building work. The model for each step is noted in the prompt log.
  - Every request is in `documentation/prompt_log.md`.
  - Checks: 43 validation tests, independent recomputation of key numbers, three predictions worked out by hand, a review of every figure, and your own approval of every cleaning step, predictor and title.
- ✍️ **YOUR TEXT (Appendix C):**
