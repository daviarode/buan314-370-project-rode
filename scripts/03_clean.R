# 03_clean.R -- Prompt 5.3, "Clean the data" (applies the student-approved cleaning_plan.md, 19 steps, all option (a)).
# Purpose: build the processed analysis file from the raw NHANES 2021-2023 files, in plan order, printing rows
#          before/after each step, and write one row per step to documentation/wrangling_log.md.
# Inputs:  data/raw/{DEMO_L,DIQ_L,GHB_L,BMX_L,HIQ_L,HUQ_L}.xpt  (MCQ_L is no longer used)
#          documentation/cleaning_plan.md (the "Recommended, and why" text is copied into the log as the Why)
# Outputs: data/processed/nhanes_diabetes_adults.csv and .rds (the .rds keeps factor levels)
#          documentation/wrangling_log.md (rewritten on every run, so re-running never duplicates rows)
# Stops with "PLAN MISMATCH" if any step affects a different number of rows/values than the plan states.
suppressMessages({library(here); library(haven); library(dplyr); library(readr)})

raw <- function(f) here("data", "raw", f)
plan_lines <- readLines(here("documentation", "cleaning_plan.md"), warn = FALSE)
plan_lines <- plan_lines[grepl("^\\| [0-9]+ \\|", plan_lines)]
plan_why <- setNames(vapply(strsplit(plan_lines, "\\|"), function(p) trimws(p[6]), ""),
                     vapply(strsplit(plan_lines, "\\|"), function(p) trimws(p[2]), ""))
stopifnot(length(plan_why) == 19)

logrows <- list()
expect <- function(what, got, want) {
  if (!identical(as.integer(got), as.integer(want)))
    stop(sprintf("PLAN MISMATCH: %s: got %s, plan says %s", what, got, want), call. = FALSE)
}
fmtn <- function(x) format(x, big.mark = ",", trim = TRUE)
step <- function(n, what, before, after) {
  message(sprintf("Step %2d | rows before %s | rows after %s | %s", n, fmtn(before), fmtn(after), what))
  logrows[[length(logrows) + 1]] <<- c(as.character(n), what, plan_why[[as.character(n)]], fmtn(before), fmtn(after), "03_clean.R")
}

# ---- Step 1: join ----
comps <- c("DEMO", "DIQ", "GHB", "BMX", "HIQ", "HUQ")
dat <- setNames(lapply(comps, function(k) read_xpt(raw(paste0(k, "_L.xpt")))), comps)
for (k in comps) stopifnot(!anyDuplicated(dat[[k]]$SEQN))
d <- Reduce(function(a, k) left_join(a, dat[[k]], by = "SEQN"), setdiff(comps, "DEMO"), dat$DEMO)
expect("step 1 rows", nrow(d), 11933); expect("step 1 duplicated SEQN", anyDuplicated(d$SEQN), 0)
n_cols_joined <- ncol(d)
step(1, sprintf("Left-joined DIQ_L, GHB_L, BMX_L, HIQ_L, HUQ_L onto DEMO_L by SEQN (all 1:1): %s rows x %d columns; no row lost or duplicated.", fmtn(nrow(d)), n_cols_joined),
     nrow(d), nrow(d))

# ---- Step 2: adults 20+ ----
b <- nrow(d); d <- d %>% filter(RIDAGEYR >= 20); expect("step 2 rows after", nrow(d), 7809)
step(2, sprintf("Kept RIDAGEYR >= 20; dropped %s rows aged under 20.", fmtn(b - nrow(d))), b, nrow(d))

# ---- Step 3: has HbA1c ----
b <- nrow(d); d <- d %>% filter(!is.na(LBXGH)); expect("step 3 rows after", nrow(d), 5767)
expect("step 3 dropped", b - nrow(d), 2042)
step(3, sprintf("Kept non-missing LBXGH (HbA1c); dropped %s adults with no lab result.", fmtn(b - nrow(d))), b, nrow(d))
N <- nrow(d)

# ---- Step 4: borderline flag (borderline counted as not diagnosed; diagnosed itself is built in step 15) ----
expect("step 4 borderline", sum(d$DIQ010 == 3, na.rm = TRUE), 213)
d$borderline <- as.integer(d$DIQ010 == 3); d$borderline[is.na(d$DIQ010)] <- 0L
step(4, sprintf("Created borderline = 1 where DIQ010 = 3 (else 0): %d values = 1. Borderline people are coded not diagnosed in step 15; no rows dropped.", sum(d$borderline)), N, N)

# ---- Step 5: income ratio missing ----
n5 <- sum(is.na(d$INDFMPIR)); expect("step 5 missing income ratio", n5, 738)
step(5, sprintf("Kept rows with missing INDFMPIR; numeric ratio left NA (%d values); they get income_band = \"Not reported\" in step 7.", n5), N, N)

# ---- Step 6: top/bottom codes kept ----
n6a <- sum(d$INDFMPIR == 5, na.rm = TRUE); n6b <- sum(d$INDFMPIR == 0, na.rm = TRUE)
expect("step 6 at 5.0", n6a, 1288); expect("step 6 at 0", n6b, 47)
step(6, sprintf("No change: INDFMPIR kept as recorded (%d values at the 5.0 top code, %d at 0).", n6a, n6b), N, N)

# ---- Step 7: income bands ----
d$income_band <- factor(case_when(is.na(d$INDFMPIR) ~ "Not reported", d$INDFMPIR < 1.3 ~ "Below 1.3",
                                  d$INDFMPIR < 3.5 ~ "1.3 to under 3.5", TRUE ~ "3.5 and above"),
                        levels = c("Below 1.3", "1.3 to under 3.5", "3.5 and above", "Not reported"))
tb <- table(d$income_band)
step(7, sprintf("Created income_band from INDFMPIR (<1.3 / 1.3 to <3.5 / >=3.5 / NA = Not reported): %s.",
                paste(sprintf("%s = %d", names(tb), as.integer(tb)), collapse = ", ")), N, N)

# ---- Step 8: usual place of care ----
n8a <- sum(d$HUQ030 == 3); n8b <- sum(d$HUQ030 == 7); expect("step 8 code 3", n8a, 34); expect("step 8 code 7", n8b, 1)
d$usual_place_of_care <- factor(case_when(d$HUQ030 %in% c(1, 3) ~ "Yes", d$HUQ030 == 2 ~ "No"), levels = c("Yes", "No"))
step(8, sprintf("HUQ030 -> usual_place_of_care: 1 or 3 = Yes (%d values of code 3 recoded to Yes), 2 = No, 7 (Refused) -> NA (%d value).", n8a, n8b), N, N)

# ---- Step 9: insurance ----
n9d <- sum(d$HIQ011 == 9); n9r <- sum(d$HIQ011 == 7)
expect("step 9 code 9 (Don't know)", n9d, 7); expect("step 9 code 7 (Refused)", n9r, 2); expect("step 9 total", n9d + n9r, 9)
d$insured <- factor(case_when(d$HIQ011 == 1 ~ "Yes", d$HIQ011 == 2 ~ "No"), levels = c("Yes", "No"))
step(9, sprintf("HIQ011 -> insured: 1 = Yes, 2 = No; 9 (Don't know, %d values) and 7 (Refused, %d values) -> NA: %d values in total (student-approved correction to the plan row).", n9d, n9r, n9d + n9r), N, N)

# ---- Step 10: BMI missing ----
n10 <- sum(is.na(d$BMXBMI)); expect("step 10 missing BMI", n10, 81)
step(10, sprintf("Kept rows with missing BMXBMI; BMI left NA (%d values).", n10), N, N)

# ---- Step 11: BMI 11.1 ----
n11 <- sum(d$BMXBMI < 12, na.rm = TRUE); expect("step 11 BMI < 12", n11, 1); expect("step 11 SEQN", d$SEQN[which(d$BMXBMI < 12)], 141941)
step(11, sprintf("No change: BMI kept as measured (%d value below 12: %s, SEQN 141941).", n11, format(min(d$BMXBMI, na.rm = TRUE), nsmall = 1)), N, N)

# ---- Step 12: age top code ----
n12 <- sum(d$RIDAGEYR == 80); expect("step 12 age 80", n12, 321)
step(12, sprintf("No change: age kept as recorded (%d values equal 80, meaning 80 or older).", n12), N, N)

# ---- Step 13: education ----
n13 <- sum(d$DMDEDUC2 == 9); expect("step 13 education 9", n13, 2); expect("step 13 education 7", sum(d$DMDEDUC2 == 7), 0)
edu_lv <- c("Less than 9th grade", "9-11th grade (Includes 12th grade with no diploma)", "High school graduate/GED or equivalent",
            "Some college or AA degree", "College graduate or above")
d$education <- factor(d$DMDEDUC2, levels = 1:5, labels = edu_lv)
step(13, sprintf("DMDEDUC2 code 9 (Don't know) -> NA in education (%d values).", n13), N, N)

# ---- Step 14: codes -> labeled factors ----
d$sex <- factor(d$RIAGENDR, levels = c(1, 2), labels = c("Male", "Female"))
d$race_ethnicity <- factor(d$RIDRETH3, levels = c(1, 2, 3, 4, 6, 7),
  labels = c("Mexican American", "Other Hispanic", "Non-Hispanic White", "Non-Hispanic Black", "Non-Hispanic Asian", "Other Race - Including Multi-Racial"))
stopifnot(!anyNA(d$sex), !anyNA(d$race_ethnicity))
step(14, "Converted numeric codes to factors with CDC labels in code order: sex (RIAGENDR), race_ethnicity (RIDRETH3, 6 groups), education (DMDEDUC2), insured (HIQ011), usual_place_of_care (HUQ030), income_band (step 7). DIQ010/DIQ050/DIQ070 became 0/1 indicators in steps 15-16; SDMVPSU kept as its numeric design code. Type change only; no values changed.", N, N)

# ---- Step 15: diagnosed ----
d$diagnosed <- case_when(d$DIQ010 == 1 ~ 1L, d$DIQ010 %in% c(2, 3) ~ 0L)
expect("step 15 diagnosed NA", sum(is.na(d$diagnosed)), 0)
step(15, sprintf("Created diagnosed from DIQ010: 1 = Yes (%d values), 0 = No or Borderline (%d values).", sum(d$diagnosed == 1), sum(d$diagnosed == 0)), N, N)

# ---- Step 16: treatment (diagnosed only) ----
n16a <- sum(d$DIQ070 == 9, na.rm = TRUE); expect("step 16 DIQ070 = 9", n16a, 4)
n16b <- sum(d$DIQ070 == 9 & d$diagnosed == 1, na.rm = TRUE)
n16c <- sum(!is.na(d$DIQ050) & d$diagnosed == 0); n16d <- sum(d$DIQ070 %in% c(1, 2) & d$diagnosed == 0)
yn <- function(x) case_when(x == 1 ~ 1L, x == 2 ~ 0L)
d$insulin <- ifelse(d$diagnosed == 1, yn(d$DIQ050), NA_integer_)
d$pills   <- ifelse(d$diagnosed == 1, yn(d$DIQ070), NA_integer_)
d$any_medication <- case_when(d$insulin == 1 | d$pills == 1 ~ 1L, d$insulin == 0 & d$pills == 0 ~ 0L)
d$any_medication[d$diagnosed == 0] <- NA_integer_
step(16, sprintf("Created insulin (DIQ050), pills (DIQ070), any_medication (1 if insulin or pills = 1; 0 if both 0; NA otherwise), defined only where diagnosed = 1. Don't know (DIQ070 = 9, %d values in the frame, matching the plan) -> NA: %d among diagnosed, %d among not diagnosed. Also set to NA for not-diagnosed people who answered: %d DIQ050 and %d DIQ070 answers.",
                 n16a, n16b, n16a - n16b, n16c, n16d), N, N)

# ---- Step 17: hba1c_controlled ----
d$hba1c_pct <- d$LBXGH
d$hba1c_controlled <- ifelse(d$diagnosed == 1, as.integer(d$hba1c_pct < 7), NA_integer_)
step(17, sprintf("Created hba1c_controlled = 1 if HbA1c < 7 among diagnosed (%d values), 0 if >= 7 (%d values), NA if not diagnosed (%d values).",
                 sum(d$hba1c_controlled == 1, na.rm = TRUE), sum(d$hba1c_controlled == 0, na.rm = TRUE), sum(is.na(d$hba1c_controlled))), N, N)

# ---- Step 18: possible_undiagnosed ----
d$possible_undiagnosed <- as.integer(d$diagnosed == 0 & d$hba1c_pct >= 6.5)
step(18, sprintf("Created possible_undiagnosed = 1 if diagnosed = 0 and HbA1c >= 6.5 (%d values = 1), else 0.", sum(d$possible_undiagnosed)), N, N)

# ---- Step 19: keep project columns ----
out <- d %>% transmute(seqn = SEQN, age_years = RIDAGEYR, sex, race_ethnicity, education, income_poverty_ratio = INDFMPIR, income_band,
  bmi = BMXBMI, insured, usual_place_of_care, diagnosed, borderline, insulin, pills, any_medication,
  hba1c_pct, hba1c_controlled, possible_undiagnosed, wt_phlebotomy = WTPH2YR, psu = SDMVPSU, strata = SDMVSTRA)
out <- out %>% mutate(seqn = as.integer(seqn), psu = as.integer(psu), strata = as.integer(strata))
step(19, sprintf("Kept %d project columns (renamed to snake_case) out of %d in the joined file; dropped the rest.", ncol(out), n_cols_joined), N, N)

# ---- write ----
dir.create(here("data", "processed"), showWarnings = FALSE, recursive = TRUE)
write_csv(out, here("data", "processed", "nhanes_diabetes_adults.csv"))
saveRDS(out, here("data", "processed", "nhanes_diabetes_adults.rds"))
lg <- c("# Wrangling log", "",
  "Written by `scripts/03_clean.R` (rewritten on every run). One row per step of the approved cleaning plan; for value-level recodes rows before = rows after.", "",
  "| Step | What changed | Why | Rows before | Rows after | Script |", "|---|---|---|---|---|---|",
  vapply(logrows, function(r) paste0("| ", paste(r, collapse = " | "), " |"), ""))
writeLines(lg, here("documentation", "wrangling_log.md"))
message(sprintf("Wrote %d rows x %d columns to data/processed/nhanes_diabetes_adults.{csv,rds}", nrow(out), ncol(out)))
