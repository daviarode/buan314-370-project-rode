# Validation report

Written by `scripts/04_validate.R` (checks only; no data changed). 43 PASS, 0 FAIL.

| Test | Result | Detail |
|---|---|---|
| seqn unique | PASS | 5767 rows, 5767 distinct |
| row count == 5767 | PASS | rows = 5767 |
| age_years within CDC range | PASS | observed 20 to 80; CDC 20 to 80 |
| income_poverty_ratio within CDC range | PASS | observed 0 to 5; CDC 0 to 5 |
| bmi within CDC range | PASS | observed 11.1 to 74.8; CDC 11.1 to 74.8 |
| hba1c_pct within CDC range | PASS | observed 3.2 to 17.1; CDC 3.2 to 17.1 |
| wt_phlebotomy within CDC range | PASS | observed 4391.82206 to 241728.85724; CDC 0 to 241728.85724 |
| psu within CDC range | PASS | observed 1 to 2; CDC 1 to 2 |
| strata within CDC range | PASS | observed 173 to 187; CDC 173 to 187 |
| sex is a factor with exactly the codebook levels | PASS | Male; Female |
| race_ethnicity is a factor with exactly the codebook levels | PASS | Mexican American; Other Hispanic; Non-Hispanic White; Non-Hispanic Black; Non-Hispanic Asian; Other Race - Including Multi-Racial |
| education is a factor with exactly the codebook levels | PASS | Less than 9th grade; 9-11th grade (Includes 12th grade with no diploma); High school graduate/GED or equivalent; Some college or AA degree; College graduate or above |
| income_band is a factor with exactly the codebook levels | PASS | Below 1.3; 1.3 to under 3.5; 3.5 and above; Not reported |
| insured is a factor with exactly the codebook levels | PASS | Yes; No |
| usual_place_of_care is a factor with exactly the codebook levels | PASS | Yes; No |
| income_band consistent with income_poverty_ratio | PASS |  |
| diagnosed in {0,1,NA} | PASS |  |
| borderline in {0,1,NA} | PASS |  |
| insulin in {0,1,NA} | PASS |  |
| pills in {0,1,NA} | PASS |  |
| any_medication in {0,1,NA} | PASS |  |
| hba1c_controlled in {0,1,NA} | PASS |  |
| possible_undiagnosed in {0,1,NA} | PASS |  |
| diagnosed and borderline have no NA | PASS |  |
| insulin is NA whenever diagnosed != 1 | PASS | 0 non-NA among diagnosed = 0 |
| pills is NA whenever diagnosed != 1 | PASS | 0 non-NA among diagnosed = 0 |
| any_medication is NA whenever diagnosed != 1 | PASS | 0 non-NA among diagnosed = 0 |
| hba1c_controlled is NA whenever diagnosed != 1 | PASS | 0 non-NA among diagnosed = 0 |
| borderline == 1 implies diagnosed == 0 | PASS |  |
| any_medication consistent with insulin/pills | PASS |  |
| hba1c_controlled consistent with hba1c_pct | PASS |  |
| possible_undiagnosed consistent with diagnosed and hba1c_pct | PASS |  |
| log has steps 1 to 19 once each | PASS | 19 rows |
| log: each step's rows before = previous step's rows after | PASS |  |
| log: starts at 11,933 and ends at the processed row count | PASS | 11933 -> 5767 vs 5767 rows |
| log: only steps 2 and 3 remove rows (4,124 and 2,042) | PASS |  |
| raw recomputation: same people (SEQN set) | PASS | 5767 vs 5767 |
| raw recomputation: diagnosed count | PASS | processed 819, raw 819 |
| raw recomputation: share diagnosed | PASS | processed 0.1420, raw 0.1420 |
| raw recomputation: borderline count | PASS | processed 213, raw 213 |
| raw recomputation: insulin yes/no counts among diagnosed | PASS |  |
| raw recomputation: pills yes/no counts among diagnosed | PASS |  |
| raw recomputation: possible_undiagnosed count | PASS | processed 152, raw 152 |
