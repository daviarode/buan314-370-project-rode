# Prompt 1.4 critique: problem statements, draft 1 (2026-12-08)

Problems only. Nothing is rewritten for you. Checked against the five parts (decision-maker, decision or need, outcome measure with units, scope, value) and the Part 1 checkpoint. Assistant: Opus.

## Descriptive: "correlation between diabetes diagnosis rates and treatments with socioeconomic factors."
1. **Decision-maker missing.** No role is named; you chose a county public health director.
2. **Decision or need missing.** It doesn't say what the reader has to decide or understand.
3. **Outcome has no units.** "Diagnosis rates" needs the measurable version, e.g. the percent of adults ever told they have diabetes.
4. **Vague word: "treatments."** Name what is measured and in whom, e.g. the percent of *diagnosed* adults taking insulin or pills, or the percent with HbA1c under 7%.
5. **Vague word: "socioeconomic factors."** Name the dimensions you will compare across: income-to-poverty band, insurance, usual place of care. **Race/ethnicity**, which you chose as a core dimension, is not in the statement, and "socioeconomic" does not cover it.
6. **"Correlation" names a method, not a question.** The descriptive version should state an outcome compared across groups, answerable with summaries and charts.
7. **Scope missing.** It doesn't say what one row is (one adult aged 20+ with an HbA1c result), or the population, place and period (U.S. civilian non-institutionalized, Aug 2021–Aug 2023).
8. **Value missing.** It doesn't say what changes for the decision-maker once they know.

A classmate could not tell what one row of the data is. **Problems: 8**

## Predictive: "trying to forecast whether or not a person will have diabetes and get diagnosed and receive treatment based on those factors."
1. **Decision-maker missing.**
2. **Decision or need missing.** It doesn't say what the forecast is for.
3. **The regression sub-specification (numeric target) is missing.** You chose HbA1c (%), and the statement doesn't mention it.
4. **Three yes/no outcomes are bundled together** ("have diabetes," "get diagnosed," "receive treatment"). The classification sub-specification needs exactly one yes/no target; you chose "ever told by a doctor you have diabetes."
5. **"Receive treatment" only exists for people already diagnosed,** so it can't be predicted for everyone with the same rows as the other targets.
6. **"Will have" implies future onset.** The data record whether a person has *already* been told they have diabetes, not who will develop it later.
7. **Moment of prediction missing.** It doesn't say when the forecast is made or what is known at that moment (e.g. before any lab test).
8. **Vague phrase: "those factors."** List the predictors known at the moment of prediction.
9. **Scope missing** (row, population, place, period).
10. **Value missing.**
11. **"Trying to"** describes your effort, not the problem.

**Problems: 11**

## Prescriptive: "better health insurance policies and optimize that based on socioeconomic factors"
1. **Decision-maker missing.** Also, a county public health director does not set health insurance policy, so the decision is not one this decision-maker controls. Either the decision or the decision-maker has to change so they match, and all three statements need the same decision-maker.
2. **Decision variable unclear: "better health insurance policies."** It doesn't say what quantity the decision-maker chooses (e.g. how many screenings to allocate to each group).
3. **Vague word: "optimize."** No objective says what is maximized or minimized, in units.
4. **Constraint missing.** At least one is required, e.g. a fixed budget or number of screenings.
5. **Vague words: "better," "socioeconomic factors."**
6. **Scope missing.**
7. **Value missing.**
8. **The lever isn't in the data, and the statement doesn't say so.** Insurance policy terms are not in NHANES. Room to grow allows a concern here only if you can say what data are missing.

**Problems: 8**

## Across all three
- No statement names the decision-maker, so the checkpoint "all three are about the same decision-maker" fails.
- None can be said aloud in 20 seconds in a way that tells a classmate what one row is.

**Total problems: 27** (8 / 11 / 8). Use `statement_factsheet.md` for the ingredients. The next draft should bring each count down.
