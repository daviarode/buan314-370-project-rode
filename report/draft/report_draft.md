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

Deciding How to Diagnose Diabetes

Davia Rode

December 20, 2026


---

## Executive summary (at most 250 words)

- **Course asks for:** the problem, the data, your **three main findings with numbers**, what the models can and cannot predict, and what you recommend.
- **Write this last.** Choose your three findings after you've written sections 4–6.

This is for the county public health director to decide which groups to screen first with the limited budget available. I used the CDC’s NHANES survey with 5,767 U.S. adults aged 20+, August 2021-August 2023.

From my data, diagnosis falls as income rises from 18.5% in the lowest income group to 10.2% in the highest. This doesn't just occur for a single age group. The gap is there in every single group based on age. Income does not matter equally for every group; however, some ethnic groups had smaller gaps as compared to others, like for Black adults, 18.9% in the lowest income group and 19.7% in the highest, though the sizing of the group may account for larger differences.

Additionally, some people may have diabetes and not know it, like the 152 of the 4,948 (3.1%), the group that was never told that they had diabetes but still tested at 6.5% or higher. This group would matter because they need screening urgently, but may not have the resources to get tested.

The models I created can narrow down which groups should be screened, but they can’t necessarily predict the correct diagnosis.

There are many groups in need of help, but the one that should be chosen for screening first would be older adults in a lower income group that are persons of color.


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

This report is for a county public health director. This study is significant because 18.5% of the lowest income group were diagnosed against 10.2% of the highest. With this information, they could decide where to send screening or outreach first when money and time are limited. This report will cover the predictive and descriptive factors listed below.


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

The source of the data is CDC’s national health survey NHANES from August 2021 to August 2023. It covers people that live in the US and are referred to by the CDC as the civilian non-institutionalized population. One row is one person. There were 11,933 people to start off and in my analysis I used 5,767 adults and looked at age, race/ethnicity, income, BMI, insurance, diagnosis, and HbA1c. This is currently unweighted against the CDC‘s recommendation of weighting the data to match the whole country, so the percentages that I calculated describe people in the survey, not the exact national rate.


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

For data cleaning, first we reduced the count from 11,933 to 7,809, keeping adults only of 20 years or older, due to the fact that we were testing on adult diabetes and children who have diabetes typically have a different type, which is type one, that isn’t tied to weight and income in the same way. Then we reduced that number to 5,767 because we required an HbA1c result, as without this there’s nothing to compare to our prediction from our first model. We counted borderline as not diagnosed which was 213 people who were told they were borderline, not diagnosed. If we did count them, it would raise our diagnosis rate from 14.2% to about 17.9%. Lastly, income not reported was kept as its own group instead of dropping them completely; we didn’t want to remove all of their data, but couldn’t count them with our other groups. We couldn’t make up their income by guessing it and if we dropped them, we would lose about 1 in 8 people, those of whom we had perfectly good blood results. If we counted the 213 borderline people, our results would be changed the most, as previously mentioned before, the diagnosis rate would increase by nearly 3.7 points.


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

A large number of adults have an HbA1c of above 5.7% within this study (n=5,767). Figure 1 shows a median of 5.5%, with about 39.9% (n=2,299) in the prediabetic range and above the diabetic threshold. There is a longer tail to the right, showing that a smaller percentage trails out further in higher percentages, with about 12.5% (n=721) of the data lying above the diabetic threshold of at or above 6.5%. HbA1c is a blood test that shows the average blood sugar over the past three months. If the median rate is already within 0.2 percentage points of the prediabetic range and there are more outliers pulling the mean up, there are concerns across all boards but especially for that specific group of individuals pulling the mean up.


### 4.2 Does diagnosis differ by income? (Figure: `fig03_diag_by_income`)
- **Facts** (`eda03`):

| Income band | % diagnosed | n |
|---|---|---|
| Below 1.3 | 18.5% | 1,081 |
| 1.3 to under 3.5 | 15.8% | 1,899 |
| 3.5 and above | 10.2% | 2,049 |
| Not reported | 14.8% | 738 |


In the given study, the people with the highest diagnosis rate in terms of percentage were the lowest income group. The 1.3 is representative of family income under 1.3x the poverty line, 1.3-3.5 is from 1.3x to just under 3.5x the line, 3.5+ is at least 3.5x the line, and not reported is representative of those who didn’t report their income figure. Figure 2 shows that 18.5% (n=1,081) of the people within this poverty band were diagnosed with diabetes, as compared to the 15.8% (n=1,899) on 1.3-3.5, 10.2% on 3.5+ (n=2,049), and 14.8% not reported (n=738). The diagnosis rate from the highest band to the lowest was an 8.3 difference in percentage points and almost an 81 percent difference. The pattern of diagnosis rates was consistent in dropping as the wealth class increased. This suggests that a higher percentage of people in lower economic classes have diagnosed diabetes, but it is important to note they also may go undiagnosed and the percentage could be even higher.


### 4.3 Does diagnosis differ by race/ethnicity, and does the income pattern hold within each group? (Figure: `fig05_diag_income_by_race`)
- **Facts** (`eda04`, `eda05`):
  - Overall: Non-Hispanic Asian 12.1% (n = 315), Non-Hispanic White 12.3% (3,427), Other Hispanic 15.1% (588), Mexican American 17.2% (389), Other/Multi-racial 18.4% (365), Non-Hispanic Black 19.8% (683).
  - The lowest-minus-highest income gap ranges from −0.8 points (Non-Hispanic Black) to 18.5 points (Non-Hispanic Asian).
  - Smallest cell: n = 39.
- **Question:** Does income tell the same story in every group?

The order holds almost everywhere as lower income individuals had higher rates of being told that they had diabetes. It is important to note that the largest gap comes from smaller groups like the lowest income Asian group. Figure 3 shows the non-Hispanic Black row had a gap of -0.8, which was the only negative gap, and meant that the highest income group actually had the higher rate, even if it was only slightly. The biggest gap was non-Hispanic Asians, with a gap of 18.5 points, a difference of 23.6% (n=55) against 5.1% (n=136). The gap was extremely close for the Black group, showing that there was a similar diagnosis rate at each of the three income levels, unexpected from my hypothesis.


### 4.4 Is the income gap just age? (Figure: `fig06_diag_age_by_income`)
- **Facts** (`eda06`):
  - Diagnosed share rises from 2.0% at ages 20–29 to 22.1% at 70–79.
  - At 20–29 the bands range from 0.6% to 3.9%; at 80+, from 12.5% to 34.0%.
  - Smallest cell: n = 50.

Figure 4 shows each of the lines generally increases as age increases due to the fact that diabetes is more common in older people; however, the lowest income purple line remains above every other line at almost every age point, suggesting a clear reason for differences. Between the lowest and highest income, there was a 3.3 difference from 20-29, 12.3 at 40-49, 13.4 at 50-59, 11 at 70-79, and 21.5 percentage points at 80+. Diagnosis increases with age and goes down with income. The gap is not just age and the smallest group is n=50.


### 4.5 How do HbA1c, BMI and diagnosis relate? (Figure: `fig07_hba1c_vs_bmi`)
- **Facts** (`eda07`):
  - r(HbA1c, BMI) = 0.19 (n = 5,686).
  - Mean HbA1c rises from 5.54% at normal BMI (n = 1,434) to 6.23% at BMI 40+ (n = 528).
  - Median HbA1c: 7.0% among diagnosed, 5.5% among not diagnosed.

Figure 5 shows that HbA1c increases as BMI increases which we can see from the mean rising from 5.54% at normal BMI (n=1,434) to 6.23% at BMI 40+. The correlation is fairly weak at 0.19 (n=5,686), as the dots form less of a pattern, more of a cloud. The middle person having an HbA1c of 7.0% among diagnosed adults and the 5.5% among adults not diagnosed leaves a gap of 1.5 points, a larger gap than we see from the increase in BMI. These two variables tend to move together, but this chart can’t confirm that they cause one another by definition. However, this test is generally used to diagnose diabetes, hence why these two variables are being measured together.


### 4.6 Does HbA1c differ by race/ethnicity? (Figure: `fig08_hba1c_by_race`)
- **Facts** (`eda08`):
  - Medians range from 5.5% (Non-Hispanic White) to 5.7% (Non-Hispanic Black).
  - Means range from 5.69% to 6.01%.

Figure 6 shows the medians which were 5.5% for non-Hispanic White and 5.7% for non-Hispanic Black and 5.6% for every other group, showing that each group had fairly similar levels. The average has a higher spread, from 5.69% to 6.01%. The averages, however, were highest for Mexican American and non-Hispanic Black at 6.01%, suggesting more people with higher levels of HbA1c that brought the average up.


### 4.7 Treatment and control among the diagnosed (Figure: `fig10_control_by_group`)
- **Facts** (`eda09`, `eda10`), all among the 819 diagnosed:
  - **On any medication:** 81.0% for Below 1.3 (n = 200), 86.0% for 1.3–3.5 (300), 85.1% for 3.5+ (208); 85.5% insured (777) vs 74.4% uninsured (39).
  - **HbA1c under 7% (control):** 45.5% for Below 1.3 vs 51.0% for 3.5+; 49.3% insured (779) vs 33.3% uninsured (n = 39, close to the 30 minimum; say so).

This figure only covers the 819 adults that were already diagnosed. In terms of income, 45.5% of the lowest income group have HbA1c under 7% compared to 51% in the highest, a gap of 5.5 points. Insurance had a larger gap of 16 points from 49.3% insured and diagnosed to 33.3% uninsured and diagnosed, suggesting that having insurance may be linked to better blood sugar control. In terms of those diagnosed, 85.5% of those insured take the medication and only 74.4% of uninsured do. However, this only accounts for the small number of those that said they were uninsured (n=39) compared to insured (n=779), so these results should be read with caution.


### 4.8 Access and the possibly undiagnosed (no figure; a table if you want one)
- **Facts** (`eda11`, `eda12`):
  - **Diagnosed share by access:** 14.7% insured (n = 5,283) vs 8.2% uninsured (475); 15.3% with a usual place of care (5,128) vs 5.5% without (638).
  - **Possibly undiagnosed** (HbA1c 6.5%+ but never told): 152 people, 3.1% of the 4,948 not diagnosed. By income band: 3.3%, 4.6%, 1.7%, 2.9%.
- **Question:** Does lower diagnosis among the uninsured mean less diabetes, or less testing? What can and can't these data say?

Insured groups had higher percentages of diagnosed individuals at 14.7% as compared to uninsured individuals which had a rate of 8.2%. The same pattern followed for those who have a usual place of care versus those that don't. The ones that have a usual place of care had a diagnosis rate at 15.3% as compared to those who don't have a usual place at 5.5%. This pattern follows my expectation that those with less access to healthcare and insurance would have lower diagnosis rates, even if the prevalence of diabetes is higher among these groups. These groups may actually have less diabetes, or they get tested less often. The data that I have cannot prove which is true. 152 of 4,948 adults never told they have diabetes actually tested 6.5% or higher, so they may be undiagnosed.


### 4.9 Correlation matrix (Figure: `fig_corr_heatmap`)
- **Facts** (`eda14`), pairs with |r| ≥ 0.2:
  - HbA1c–diagnosed 0.62
  - insured–usual care 0.29
  - age–HbA1c 0.24
  - age–diagnosed 0.22
  - age–usual care 0.21
  - Pairwise n ranges from 4,960 to 5,767.

The strongest pair with the highest correlation with HbA1c was diagnosed, and had a correlation of 0.62. This is no surprise from our previous metrics that showed a higher percent HbA1c generally led with a higher diagnosis rate. Every other variable had a weak correlation, like age at 0.24 and BMI at 0.19. This means that for our future models, no single factor that we are predicting from is strongly correlated with HbA1c, so it might not predict as accurately as we want.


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

This model was used as a prediction for HbA1c for 5,686 adults. It tests age, BMI, income group, and race/ethnicity. I chose these four variables because age, income group and race can be known without a blood test and BMI has a positive correlation with HbA1c, is linked to it, and can also be known without a blood test.

Holding the other factors fixed for everything following, with each extra year of age HbA1c was higher by 0.018 points, as expected, knowing that diabetes is more common at older ages. For BMI, each extra BMI point resulted in a higher HbA1c by 0.029 points, also expected from our data. For lowest income as compared with the highest income group, HbA1c was higher by 0.23 points, for middle income compared with the highest income group, HbA1c was higher by 0.151 points, for income not reported compared with highest income group, it was higher by 0.122 points. The lowest and middle income results were as expected from our data, knowing that lower income individuals were diagnosed at higher rates in our study. For every ethnicity/race compared with non-Hispanic White adults, Mexican Americans were higher by 0.406 points, non-Hispanic Black higher by 0.306, other Hispanic higher by 0.212, non-Hispanic Asian higher by 0.325, and other or multiracial higher by 0.242. This was also expected from our hypothesis and from our data that people of color would have higher HbA1c levels.

This only explains about 12.5% of the differences between people in the model, not accounting for the large portion of things not included in the model, like diet, family history, medication, etc. The model was off by 1.04 points which doesn’t seem like a lot but could be the change in an answer from fine to diabetes. Ordinary guesses are fairly well assessed, but the model never guesses above a certain threshold of 7.2%, seen in Figure 9, missing the individuals a health director might care the most about. Figure 10 is also usually close, but when wrong, guesses are too low. I might test it to say what kinds of people are more likely to have it but not to tell one particular person if they do; if we miss it because their results are abnormally high, we’re sending them away at a serious health concern–not acceptable.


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

This model predicts the chance that someone has been diagnosed with diabetes for 5,686 adults. It uses the same facts in the previous section for the same reasons. Holding other factors constant, each number is percentage points added to the chance of being diagnosed with the comparison. For each extra year of age, the chance is higher by 0.48; for each extra BMI point, it’s higher by 0.82 points. For lowest income compared with the highest the chance is higher by 6.9. For middle income with the highest the chance is higher by 3.8. For each race compared with non-Hispanic White, Mexican Americans were higher by 6.8, other Hispanic by 4.7, non-Hispanic Black by 6.5, non-Hispanic Asian by 5.8, and other or multiracial by 6.4. These predictions are consistent once again for the same reason in the last model.

How good of a prediction this is is explained by R², which was 0.094; therefore, only about 9.4% of the difference can be explained. The model almost never says yes for a diagnosis and needs a chance of 50% or more; it only said yes for 1 of 798 diagnosed adults. The 86% correct term is misleading because it almost always just guesses no and that would always give it an 86% correctness level. Figure 11 is more useful as the diagnosed individuals tend to score higher and though there is a lot of overlap, it is still useful for the director to decide who to reach out to.


### 5.3 Scenario predictions (`model_scenarios.csv`; none reach beyond the data)

| Case | Predicted HbA1c | Predicted chance diagnosed |
|---|---|---|
| 1. 55 yrs, BMI 32, income Below 1.3, Non-Hispanic Black | 6.18% | 24.4% |
| 2. 55 yrs, BMI 32, income 3.5+, Non-Hispanic White | 5.64% | 11.0% |
| 3. 35 yrs, BMI 24, income 1.3–3.5, Mexican American | 5.62% | 5.4% |


In this scenario from three made-up people, we compared across all three using slightly different characteristics. Person number one and person number two have the same age and BMI, but differ in income and race/ethnicity. Person 1 has a higher predicted HbA1c of 6.18%, and chance of being diagnosed at 24.4%, as our data suggests that lower income people of color are more likely to be diagnosed with diabetes and tend to have a higher HbA1c. Person number three is younger and has a lower BMI; therefore, they’re predicted to have a lower HbA1c as younger people and those with lower BMIs are expected to have a lower likelihood to be diagnosed with diabetes. Person number two and person number three fall slightly below the prediabetic range, but person number one falls into the prediabetic range; however, person number one has the highest chance, but it is still under 50% so the model would potentially say no for all three and miss the diagnosis of someone like these people.


---

## 6. Findings and recommendations

- **Course asks for:** the answer to your descriptive statement, what the models add, and what the director should do or look at next.
- **Question:** Which three findings matter most for the director? These become your executive summary.

From my data, diagnosis falls as income rises from 18.5% in the lowest income group to 10.2% in the highest. This doesn't just occur for a single age group. The gap is there in every single group based on age. Income does not matter equally for every group; however, some ethnic groups had smaller gaps as compared to others, like for Black adults, 18.9% in the lowest income group and 19.7% in the highest, though the sizing of the group may account for larger differences.

Additionally, some people may have diabetes and not know it, like the 152 of the 4,948 (3.1%), the group that was never told that they had diabetes but still tested at 6.5% or higher. This group would matter because they need screening urgently, but may not have the resources to get tested.

The models I created can narrow down which groups should be screened, but they can’t necessarily predict the correct diagnosis.

There are many groups in need of help, but the one that should be chosen for screening first would be an older individual in a lower income group that is a person of color. It is important not to solely rely on certain variables completely, as they might lead to missing findings, like going by income alone would miss higher-income Black adults, which is a 19.7% makeup.

One thing that my data may not answer but is worth questioning is whether those with no healthcare or insurance have less diabetes or are just tested at lower rates. I suspect most likely the latter of the two options and something that I would look to study if I were to look deeper.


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

My report was unweighted at 14.2% against what the CDC recommended for 11.7% nationally weighted. There was also a variable that was self-reported, which was the diagnosed variable. It wasn't taken from a medical record, but rather from word of mouth. There was also a limitation for missing people; I had to remove 2,042 people without lab results; additionally, 738 people didn't report their income level. I also had smaller groups that made our results potentially more skewed with only 39 uninsured diagnosed adults and 55 individuals in the lowest income Asian group. Lastly, the models that I built were tested on the same people that they were built from so they might not work as well with new people.


---

## 8. Next steps

- **Course asks for:**
  - How the predictions could be tested and improved in BUAN 381.
  - The prescriptive statement again: the decision, the objective, the constraint, and what further data it would need.
- **Your prescriptive statement:** "better health insurance policies and optimize that based on socioeconomic factors". The course wants a decision, an objective and a constraint named here.

In my next course, I would change the composition of what my models were tested on, for example people that I haven’t seen yet. I would also add more information that we weren’t given, like I mentioned before: diet or family history, etc. I might want to add family history first to get an idea of how genetics plays more of a role and if the disease is genetically more prevalent in a certain ethnicity.

I would also look into more of the screening process as a whole, and how much each screening costs and how many workers we have to conduct screenings and the amount of appointments that are available.


---

## References
- The assistant formats these.
- **Data citation:** CDC/NCHS, NHANES August 2021 – August 2023. The wording follows CDC's citation page (see `data_provenance.md`).
- ✍️ Add anything else you relied on.

## Appendices
- **A. Codebook** and **B. Wrangling log:** built automatically from `documentation/`.
- **C. AI-use statement:** the course requires this in your words. Name the assistant(s) you used, what you used them for, and how you checked their work. Facts you can draw on:
  - Claude Code: Opus as the lead, with Sonnet assistants for delegated building work. The model for each step is noted in the prompt log.
  - Every request is in `documentation/prompt_log.md`.
  - Checks: 43 validation tests, independent recomputation of key numbers, three predictions worked out by hand, a review of every figure, and your own approval of every cleaning step, predictor and title.

I used Claude Code to write the R code that cleaned the data and made the charts, tables, and models. I also used it to build the report layout, web page, and GitHub files. It helped explain the charts and models when I was going through the data and also gave me feedback on my drafts. It checked my spelling and grammar. I chose the topic, approved the cleaning steps, picked the model variables, and wrote all of the report text and analysis. I checked its work by approving the cleaning decisions and chart titles, and also went through the charts one by one to ask about the data, and then made sure that it didn't change any of my wording when it was cleaning up my work.

