# EDA plan (Prompt 6.1), proposed 2026-12-08

Prepared by the assistant (Opus). Rows: adults 20+ with an HbA1c result (N = 5,767) unless a row says "diagnosed only". Each sub-question traces to the student's descriptive statement: "correlation between diabetes diagnosis rates and treatments with socioeconomic factors", using the working definitions in `statement_factsheet.md`. **"What I expect" (before running) and "What I found" (after) are the student's to fill in.** Delete any row you don't care about, or add one.

| # | Sub-question | Variables | Summary / comparison | Chart form | Serves (part of statement) | What I expect | What I found |
|---|---|---|---|---|---|---|---|
| 1 | How is HbA1c distributed across adults, and how many are at or above the 6.5% diabetes threshold? | hba1c_pct | median, IQR, share ≥ 5.7 and ≥ 6.5, with N | histogram with threshold lines | outcome (diabetes), one variable | | |
| 2 | What share of adults have ever been diagnosed, and how is age distributed? | diagnosed, age_years, bmi | % diagnosed with N; age and BMI summaries | bar + histogram | diagnosis rate; context | | |
| 3 | How does the diagnosis rate differ across income-to-poverty bands? | diagnosed × income_band | % diagnosed per band with N (incl. "Not reported") | bar chart with N labels | diagnosis rates × socioeconomic (income) | | |
| 4 | How does the diagnosis rate differ across race/ethnicity groups? | diagnosed × race_ethnicity | % diagnosed per group with N | bar chart (ordered) | diagnosis rates × race/ethnicity | | |
| 5 | Does the income gap in diagnosis hold within each race/ethnicity group? | diagnosed × income_band × race_ethnicity | % diagnosed per band within each group; flag cells < 30 | dot plot, panels or color by band (3 variables) | diagnosis × income × race (three at a time) | | |
| 6 | Is the income pattern just age? (Diagnosis by age group within income band) | diagnosed × age group × income_band | % diagnosed by age decade within band | line chart, color by band (3 variables) | diagnosis × income, checking an alternative explanation | | |
| 7 | How does HbA1c relate to age and BMI? | hba1c_pct × age_years, bmi | correlations with N; binned means | scatter with smoother, color by diagnosed (3 variables) | outcome × numeric drivers (num × num) | | |
| 8 | How does HbA1c differ by income band and race/ethnicity? | hba1c_pct × income_band, race_ethnicity | median/mean HbA1c per group with N | box plots by group | HbA1c × socioeconomic (num × cat) | | |
| 9 | Among the diagnosed, how does treatment (any medication, insulin) differ by income band and insurance? | any_medication, insulin × income_band, insured (diagnosed only) | % treated per group with N; flag < 30 | grouped bar | treatments × socioeconomic (cat × cat) | | |
| 10 | Among the diagnosed, how does HbA1c control (< 7%) differ by income, race/ethnicity and insurance? | hba1c_controlled × groups (diagnosed only) | % controlled per group with N | dot plot with N | treatment outcome × socioeconomic | | |
| 11 | How does access (insurance, usual place of care) differ by income band, and how do diagnosis rates differ by access? | insured, usual_place_of_care × income_band; diagnosed × access | %s with N | grouped bar | access as a socioeconomic dimension | | |
| 12 | Who has possible undiagnosed diabetes (HbA1c ≥ 6.5%, never told), by income and race/ethnicity? | possible_undiagnosed × income_band, race_ethnicity | % per group with N | bar | the gap the screening decision targets | | |
| 13 | Missing values: does income non-response differ by group, and are diagnosis rates different for the "Not reported" group? | income_band = Not reported × race, age, diagnosed | %s with N | table | missing values (required) | | |
| 14 | Correlation matrix of the numeric variables, the 0/1 targets and the 0/1 drivers | age, bmi, income_poverty_ratio, hba1c_pct, diagnosed, female, insured, usual place of care | Pearson r with N, pairwise | heat map, value in each cell, scale centered on 0 (required) | starting point for Part 8 | | |
| W | (Limitation check, not a sub-question) Weighted vs unweighted % diagnosed overall and by income band | diagnosed, wt_phlebotomy | weighted.mean vs mean | table only | representativeness note for Limitations | n/a | n/a |

Coverage check: one variable (1, 2); num × num (7); num × cat (8); cat × cat (3, 4, 9, 11); three at a time (5, 6, 7); time/place: not in the data (one national 2-year cycle); missing values (13); correlation matrix (14).

Planned figures (≥ 6, ≥ 4 forms, ≥ 2 with 3+ variables): histogram (1), bar (3/4), dot plot with panels (5), line by age × band (6), scatter + smoother colored (7), box plots (8), heat map (14). The final set is decided at the figure checkpoint.
