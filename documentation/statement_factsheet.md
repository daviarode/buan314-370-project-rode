# Fact sheet for writing the three problem statements (Part 1)

These are the ingredients you chose, not sentences. Write each statement in your own words (1–2 sentences) in `proposal.md`, then fill in the five-part table there. Prepared by the assistant (Opus), 2026-12-08.

| Part | Descriptive (what happened) | Predictive (what could happen) | Prescriptive (what should be done) |
|---|---|---|---|
| Decision-maker | County public health director | same | same |
| Decision / need | Understand which groups carry more diabetes and get less treatment, before choosing where to aim outreach | Estimate, for a resident, their HbA1c and their chance of having diagnosed diabetes **before any blood test** | Choose how to spread a fixed screening budget across groups |
| Outcome measure (units) | Share ever diagnosed (%), mean HbA1c (%), share treated (insulin/pills, %) among the diagnosed, share with HbA1c < 7% among the diagnosed | Regression target: HbA1c (%). Classification target: ever told you have diabetes (yes/no) | Number of undiagnosed cases found (people) |
| Scope | One row = one U.S. adult aged 20+ with an HbA1c result; NHANES Aug 2021–Aug 2023; U.S. civilian non-institutionalized population | same rows; moment of prediction = outreach planning, using only what is known without a lab test (age, sex, race/ethnicity, income-to-poverty ratio, insurance, usual place of care, BMI) | Decision variable: screenings per group; objective: maximize undiagnosed cases found; constraint: fixed budget or number of screenings (data needed: costs, county prevalence) |
| Comparison dimensions | Income-to-poverty band, race/ethnicity, insurance, usual place of care (and age, as context) | candidate predictors listed above | groups defined by the same dimensions |
| Value | Shows where diagnosis and treatment gaps are largest | Tells the director whom to prioritize before testing | Turns the predictions into a screening plan |

**Checks your wording must pass (course checkpoint):** all five parts in each statement; outcome with units; the descriptive one answerable with summaries and charts only; the predictive one names both targets and the moment of prediction; the prescriptive one names a decision, an objective and a constraint; a classmate can tell what one row is; avoid vague words ("improve," "insights," "factors," "optimize").

**Careful with wording:** the data show associations, so write "is associated with" or "differs by," not "causes" or "leads to." For race/ethnicity, say what is compared, not why.
