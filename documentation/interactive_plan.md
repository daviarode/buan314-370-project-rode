# Interactive report plan (Prompt 7.5), written 2026-12-20

Every figure in the static report has one row, plus the explorer. "Interactive" is used only where it answers something the printed figure cannot. Assistant's plan; the student can change any row.

| Report figure | Sub-question | Static or interactive | What the reader can do | What changes on screen | Data needed | Reason for the interaction |
|---|---|---|---|---|---|---|
| 1. HbA1c histogram | 1 | static | read it | nothing | counts per 0.1-point bin | none needed: the two threshold lines carry the message |
| 2. Diagnosed by income | 3 | static | read it | nothing | `eda03` | none needed: four labeled bars |
| 3. Diagnosed by income within race/ethnicity | 5 | **interactive** | pick one income band; point at or tap a dot | other bands fade; exact share and counts appear | `eda05` | 24 dots are hard to follow, so isolating one band shows its pattern across groups |
| 4. Diagnosed by age and income | 6 | **interactive** | switch lines on and off; point at an age | lines hide; all visible bands are listed for that age with counts | `eda06` | the lines cross and overlap at younger ages |
| 5. HbA1c against BMI | 7 | **interactive** | switch diagnosed and not diagnosed on and off; point at a dot | a group hides; values and number of people appear | rounded points with counts (BMI to 0.5, HbA1c to 0.1), smoother lines | 4,888 not-diagnosed points cover the 798 diagnosed ones |
| 6. HbA1c by race/ethnicity | 8 | static | read it | nothing | box statistics and points beyond the whiskers | none needed |
| 7. HbA1c under 7% among diagnosed | 10 | static | read it | nothing | `eda10` | none needed: six labeled values |
| 8. Correlation matrix | 14 | **interactive** | point at or tap a cell | names of both variables, r and n appear | `eda14` matrix and pairwise n | the count differs by pair and does not fit in the cells |
| 9. Predicted against actual HbA1c | model 1 | static | read it | nothing | rounded points with counts | none needed |
| 10. Prediction errors | model 1 | static | read it | nothing | rounded points with counts | none needed |
| 11. Predicted probability by actual status | model 2 | static | read it | nothing | share of rows per 0.05 bin | none needed |

**Explorer.** Question: in one race/ethnicity group and age range, how does the outcome differ across income bands?
- Control 1: race/ethnicity group (starts at "All groups"). Control 2: age range, from and to (starts at 20-29 to 80+). Control 3: outcome, either ever diagnosed or HbA1c at 6.5% or higher (starts at ever diagnosed).
- What updates: a bar chart by income band, one summary sentence with the count, and a small table. Groups under 30 people are flagged. An empty selection shows a message.
- Data: counts by race/ethnicity, age group and income band (168 cells). No person-level identifiers.

**What is lost:** figures 5, 9 and 10 have 5,686 points, more than the 5,000 guide. People with the same rounded values are drawn as one dot with a count, so nobody is dropped, but positions are rounded.

**Check:** 11 report figures, 11 rows. None missing. Four are interactive; at least three are required.
