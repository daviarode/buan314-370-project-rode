# 03b_codebook.R -- Prompt 5.4: writes documentation/codebook.md from the processed file and the CDC .htm codebooks.
# Inputs:  data/processed/nhanes_diabetes_adults.rds; data/raw/*_L.htm (CDC labels)
# Output:  documentation/codebook.md (rewritten each run). Types, ranges/levels and share missing are computed, never typed.
# Where CDC is silent the entry says UNDOCUMENTED.
suppressMessages({library(here)})
src <- readLines(here("scripts", "02_audit.R"))   # reuse the CDC codebook parser (clean(), cb()) defined there
comps <- c("DEMO", "DIQ", "GHB", "BMX", "HIQ", "HUQ", "MCQ")
raw <- function(f) here("data", "raw", f)
eval(parse(text = src[grep("^clean <- function", src):(grep("^# ---------- join", src) - 1)]))
d <- readRDS(here("data", "processed", "nhanes_diabetes_adults.rds"))
N <- nrow(d)

# one entry per variable: label, units, source variable(s), transformation, notes. Everything else is computed.
cdc <- function(v) { x <- cb(v); if (is.null(x)) "UNDOCUMENTED" else sprintf("%s.htm, %s: \"%s\"", x$file, v, x$label) }
M <- list(
 seqn = list("Respondent sequence number (unique person ID)", "-", "SEQN", "none (as recorded)", cdc("SEQN")),
 age_years = list("Age at screening", "years", "RIDAGEYR", "kept as recorded; plan step 12 (80 = 80 or older); adults 20+ only, plan step 2", paste0(cdc("RIDAGEYR"), ". CDC: 80 = \"80 years of age and over\".")),
 sex = list("Sex", "-", "RIAGENDR", "1/2 -> factor Male/Female; plan step 14", paste0(cdc("RIAGENDR"), ". CDC code 1 Male, 2 Female.")),
 race_ethnicity = list("Race/Hispanic origin (6 groups)", "-", "RIDRETH3", "codes 1,2,3,4,6,7 -> factor with CDC labels in code order; plan step 14", paste0(cdc("RIDRETH3"), ". CDC has no code 5.")),
 education = list("Education level, adults 20+", "-", "DMDEDUC2", "codes 1-5 -> factor; 9 (Don't know) -> NA; plan steps 13, 14", paste0(cdc("DMDEDUC2"), ". CDC: asked of adults 20+.")),
 income_poverty_ratio = list("Ratio of family income to poverty", "ratio (CDC gives no unit)", "INDFMPIR", "kept as recorded, NA kept, zeros kept; plan steps 5, 6", paste0(cdc("INDFMPIR"), ". CDC: 5 = \"Value greater than or equal to 5.00\" (top code).")),
 income_band = list("Income band from the poverty ratio", "-", "INDFMPIR", "<1.3 = Below 1.3; >=1.3 and <3.5 = 1.3 to under 3.5; >=3.5 = 3.5 and above; NA = Not reported; plan step 7", "Derived (plan step 7); cut points are the student's approved choice, not CDC's. Band levels are not defined in the CDC codebook."),
 bmi = list("Body mass index", "kg/m**2", "BMXBMI", "kept as recorded, NA kept, 11.1 kept; plan steps 10, 11", cdc("BMXBMI")),
 insured = list("Covered by health insurance", "-", "HIQ011", "1 = Yes, 2 = No; 7 (Refused) and 9 (Don't know) -> NA; plan steps 9, 14", cdc("HIQ011")),
 usual_place_of_care = list("Has a routine place to go for healthcare", "-", "HUQ030", "1 or 3 -> Yes; 2 -> No; 7/9 -> NA; plan steps 8, 14", paste0(cdc("HUQ030"), ". CDC 3 = \"There is more than one place\", counted as Yes.")),
 diagnosed = list("Doctor told you have diabetes", "-", "DIQ010", "1 if DIQ010 = 1 (Yes); 0 if 2 (No) or 3 (Borderline); plan step 15", paste0("Derived from DIQ010. ", cdc("DIQ010"))),
 borderline = list("Doctor said borderline diabetes", "-", "DIQ010", "1 if DIQ010 = 3 else 0; plan step 4", paste0("Derived flag; the 1s are coded diagnosed = 0. ", cdc("DIQ010"))),
 insulin = list("Taking insulin now (diagnosed only)", "-", "DIQ050", "1 = Yes, 0 = No, only where diagnosed = 1; NA otherwise and for 7/9; plan step 16", cdc("DIQ050")),
 pills = list("Takes diabetic pills to lower blood sugar (diagnosed only)", "-", "DIQ070", "1 = Yes, 0 = No, only where diagnosed = 1; NA otherwise and for 7/9; plan step 16", cdc("DIQ070")),
 any_medication = list("Takes insulin or diabetic pills (diagnosed only)", "-", "insulin, pills", "1 if insulin = 1 or pills = 1; 0 if both 0; otherwise NA; NA if not diagnosed; plan step 16", "Derived from insulin and pills; no CDC variable."),
 hba1c_pct = list("Glycohemoglobin (HbA1c)", "%", "LBXGH", "none (as recorded); only people with a result kept, plan step 3", cdc("LBXGH")),
 hba1c_controlled = list("HbA1c under 7% (diagnosed only)", "-", "hba1c_pct, diagnosed", "1 if hba1c_pct < 7, 0 if >= 7, among diagnosed = 1; NA if not diagnosed; plan step 17", "Derived; the 7% cut point is the ADA treatment goal cited in the plan, not a CDC variable."),
 possible_undiagnosed = list("Not diagnosed but HbA1c at or above 6.5%", "-", "hba1c_pct, diagnosed", "1 if diagnosed = 0 and hba1c_pct >= 6.5, else 0; plan step 18", "Derived; the 6.5% cut point is the ADA diagnostic threshold cited in the plan, not a CDC variable. Descriptive only."),
 wt_phlebotomy = list("Phlebotomy 2-year weight", "people represented", "WTPH2YR", "none (as recorded)", paste0(cdc("WTPH2YR"), ". Unit from the CDC NHANES weighting tutorial (https://wwwn.cdc.gov/nchs/nhanes/tutorials/weighting.aspx): a sample weight is \"a measure of the number of people in the population represented by that sampled person.\"")),
 psu = list("Masked variance pseudo-PSU", "-", "SDMVPSU", "none (as recorded)", cdc("SDMVPSU")),
 strata = list("Masked variance pseudo-stratum", "-", "SDMVSTRA", "none (as recorded)", cdc("SDMVSTRA"))
)
stopifnot(setequal(names(M), names(d)))
codes01 <- list(diagnosed = c("not diagnosed (No or Borderline)", "diagnosed (Yes)"), borderline = c("not borderline", "DIQ010 = Borderline"),
  insulin = c("No", "Yes"), pills = c("No", "Yes"), any_medication = c("neither insulin nor pills", "insulin or pills"),
  hba1c_controlled = c("HbA1c >= 7", "HbA1c < 7"), possible_undiagnosed = c("not flagged", "not diagnosed and HbA1c >= 6.5"))
fmt <- function(x) format(round(x, 3), trim = TRUE, scientific = FALSE, big.mark = "")
rows <- vapply(names(d), function(v) {
  x <- d[[v]]; m <- M[[v]]
  type <- if (is.factor(x)) "factor" else if (v %in% names(codes01)) "integer (0/1)" else class(x)[1]
  allowed <- if (is.factor(x)) paste(sprintf("%s", levels(x)), collapse = "; ")
             else if (v %in% names(codes01)) paste0("0 = ", codes01[[v]][1], "; 1 = ", codes01[[v]][2])
             else if (v == "seqn") sprintf("unique integers %d to %d", min(x), max(x))
             else paste0(fmt(min(x, na.rm = TRUE)), " to ", fmt(max(x, na.rm = TRUE)))
  nm <- sum(is.na(x))
  miss <- sprintf("%s (%.1f%%)", format(nm, big.mark = ","), 100 * nm / N)
  paste0("| ", paste(c(v, m[[1]], type, m[[2]], allowed, miss, m[[3]], m[[4]], m[[5]]), collapse = " | "), " |")
}, "")
writeLines(c("# Codebook", "",
  sprintf("Written by `scripts/03b_codebook.R` from `data/processed/nhanes_diabetes_adults.rds` (%s rows, %d columns). Types, ranges, levels and share missing are computed from that file; labels come from the CDC .htm codebooks in `data/raw`. UNDOCUMENTED = CDC is silent. Plan steps refer to `documentation/cleaning_plan.md`. Missing = NA, out of %s rows. Ranges are the observed range in the processed file.", format(N, big.mark = ","), ncol(d), format(N, big.mark = ",")), "",
  "| Name | Label | Type | Units | Allowed values | Missing | From | Transformation | Notes |", "|---|---|---|---|---|---|---|---|---|", rows),
  here("documentation", "codebook.md"))
message("Wrote documentation/codebook.md (", ncol(d), " variables)")
