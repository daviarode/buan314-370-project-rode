# Evidence for the postmortem (course Prompt 13.1)

Counts and quotations from `documentation/prompt_log.md` ("entry" = its row number) and the commit history, tallied by the assistant on 2026-12-20. No ratings and no explanations. "No record" means the log is silent. Entries 1 to 27 are dated 2026-12-08, entries 28 and 29 are 2026-12-09, and entries 30 to 37 were logged on 2026-12-20 (30 and 31 were logged late).

| Task | Prompts from the student | Asked again or corrected the assistant | Checkpoints or checks that failed first time | Assistant errors the student caught | Sent back to an earlier part |
|---|---|---|---|---|---|
| Brainstorming research questions | 1 (entry 6) | no record | no record | no record | no record |
| Refining the problem statements | 2 (12, 13) | 1 (13: "my professor altered the rules in class and said i just need the bare minimum statements to go off of") | 1 (12: the Prompt 1.4 critique listed problems with draft 1) | no record | no record |
| Searching for data | 1 (6) | no record | no record | no record | no record |
| Checking data viability | 1 (10: "Go on NHANES") | no record | no record | no record | no record |
| Collecting data and recording provenance | 1 (5) | no record | 1 (9: an unsupported "public domain" claim was removed; settled from CDC's page in 36) | no record | 1 (36: license and citation finished later) |
| Cleaning and preprocessing | 2 (15, 16) | 1 (16: approved a corrected plan) | 2 (17: the script "stopped once at step 9 on a count mismatch"; 17 and 18: "42 PASS, 1 FAIL reported") | no record | 1 (16: back to the cleaning plan) |
| Building the codebook | 0 of its own (17 was handed to a helper model) | no record | no record | no record | 1 (36: one unit filled in later) |
| Exploratory analysis | 1 (21: "so provide the code") | no record | no record | no record | no record |
| Prototyping the visualizations | 1 (25: "Approve set + titles") | 1 (25: heat map "Yes, restyle (Rec.)") | 1 (24: overlaps and clipping found and fixed in review) | no record | 1 (36: histogram bars at 5.7 and 6.5 were drawn on the wrong side of their lines) |
| The interactive HTML report | 1 (36: "Yes, do it") | no record | 2 (36: a name clash in script 09; labels cut off at phone width) | 1 (35: the student's question showed that Prompt 7.5 had been skipped) | 1 (36: back to 7.5) |
| Regression models | 1 (22) | no record | no record | 1 (35: the same question showed "the model figures do not use the shared style (8.2)") | 1 (36: figures restyled) |
| Version control and GitHub | 6 (10, 11, 19, 26, 27, 29) | no record | no record | no record | no record |
| The replication package | 1 (28) | no record | 1 (28: the `renv.lock` "had been missing"). The fresh-copy test has not been run yet | no record | no record |
| The static report in LaTeX | 3 (28, 32, 36) | 1 (33: the student believed the report was built; the check found it was not) | 1 (32: "found and fixed three assistant errors") | no record | no record |
| Preparing the presentation | 1 (34: "the presentation no longer has to occur. He waived it.") | no record | no record | no record | no record |

Some prompts cover more than one task, so the rows do not add up to the number of entries.

## Quotations behind the errors

- **Entry 35, prompt from the student:** "did you use all of the prompts that were included on the instructions guide as I asked?" **Logged answer:** "no. Most cards in Parts 2-8 were followed in adapted wording, not pasted. Not done as written: 1.1, 1.2, 1.3, 2.1 (replaced by a multiple-choice interview), 7.4 and 7.5 (skipped)."
- **Entry 32, found by the assistant in its own work:** "the report template said NHANES oversampled some groups (CDC says this cycle did not oversample by race, Hispanic origin or income) and said seven files were joined (six were); the build guide said the cleaning script stopped twice (it stopped once)."
- **Entry 16:** "The cleaning script (Sonnet) stopped at step 9 because the plan's count (9 don't-know) didn't match the data (7 don't-know + 2 refused)."
- **Entry 18:** "One validation test failed only because CDC prints the phlebotomy-weight maximum rounded to 5 decimals. The orchestrator changed the range check".
