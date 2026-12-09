# 04_validate.R -- Prompt 5.5: checks only; changes no data. Prints a PASS/FAIL table, writes documentation/validation_report.md,
# and stops with a clear message if any test fails. Ranges and category labels come from the CDC .htm codebooks
# (parsed independently of the cleaning script); counts are recomputed from the raw DIQ010.
suppressMessages({library(here); library(haven); library(dplyr)})
src <- readLines(here("scripts", "02_audit.R"))
comps <- c("DEMO", "DIQ", "GHB", "BMX", "HIQ", "HUQ", "MCQ")
raw <- function(f) here("data", "raw", f)
eval(parse(text = src[grep("^clean <- function", src):(grep("^# ---------- join", src) - 1)]))
d <- readRDS(here("data", "processed", "nhanes_diabetes_adults.rds"))
res <- data.frame(Test = character(), Result = character(), Detail = character())
chk <- function(test, ok, detail = "") {
  ok <- isTRUE(ok); res[nrow(res) + 1, ] <<- list(test, if (ok) "PASS" else "FAIL", detail) }

# CDC range for a raw variable: [min, max] from "a to b" row and any numeric code rows
cdc_range <- function(v) { x <- cb(v)$vals; r <- numeric()
  for (i in seq_len(nrow(x))) { cd <- x$code[i]
    if (grepl(" to ", cd)) r <- c(r, as.numeric(strsplit(cd, " to ")[[1]])) else if (!is.na(suppressWarnings(as.numeric(cd))) && x$desc[i] != "No Lab Result" && !grepl("No blood", x$desc[i])) r <- c(r, as.numeric(cd)) }
  range(r) }
cdc_levels <- function(v, codes) { x <- cb(v)$vals; x$desc[match(as.character(codes), x$code)] }

chk("seqn unique", !anyDuplicated(d$seqn), sprintf("%d rows, %d distinct", nrow(d), length(unique(d$seqn))))
chk("row count == 5767", nrow(d) == 5767, paste("rows =", nrow(d)))

num <- c(age_years = "RIDAGEYR", income_poverty_ratio = "INDFMPIR", bmi = "BMXBMI", hba1c_pct = "LBXGH", wt_phlebotomy = "WTPH2YR", psu = "SDMVPSU", strata = "SDMVSTRA")
for (v in names(num)) { r <- cdc_range(num[[v]]); if (v == "age_years") r <- c(20, max(r))   # frame is adults 20+; CDC range starts at 0
  if (v == "wt_phlebotomy") r[1] <- 0
  # CDC codebooks print ranges rounded to at most 5 decimals (e.g. WTPH2YR max 241728.85724 vs stored 241728.857241...),
  # so observed values are compared at that printed precision. Added by the orchestrator 2026-12-08 after the first run
  # failed on this rounding difference alone; the bounds themselves are unchanged.
  x <- round(d[[v]], 5); chk(sprintf("%s within CDC range", v), all(x[!is.na(x)] >= r[1] & x[!is.na(x)] <= r[2]),
    sprintf("observed %s to %s; CDC %s to %s", min(x, na.rm = TRUE), max(x, na.rm = TRUE), r[1], r[2])) }

fac <- list(sex = cdc_levels("RIAGENDR", 1:2), race_ethnicity = cdc_levels("RIDRETH3", c(1, 2, 3, 4, 6, 7)),
  education = cdc_levels("DMDEDUC2", 1:5), income_band = c("Below 1.3", "1.3 to under 3.5", "3.5 and above", "Not reported"),
  insured = c("Yes", "No"), usual_place_of_care = c("Yes", "No"))
for (v in names(fac)) chk(sprintf("%s is a factor with exactly the codebook levels", v),
  is.factor(d[[v]]) && identical(levels(d[[v]]), fac[[v]]) && all(as.character(d[[v]][!is.na(d[[v]])]) %in% fac[[v]]),
  paste(levels(d[[v]]), collapse = "; "))
chk("income_band consistent with income_poverty_ratio", all(as.character(d$income_band) == case_when(is.na(d$income_poverty_ratio) ~ "Not reported",
  d$income_poverty_ratio < 1.3 ~ "Below 1.3", d$income_poverty_ratio < 3.5 ~ "1.3 to under 3.5", TRUE ~ "3.5 and above")))

bins <- c("diagnosed", "borderline", "insulin", "pills", "any_medication", "hba1c_controlled", "possible_undiagnosed")
for (v in bins) chk(sprintf("%s in {0,1,NA}", v), all(d[[v]] %in% c(0, 1, NA)))
chk("diagnosed and borderline have no NA", !anyNA(d$diagnosed) && !anyNA(d$borderline) && !anyNA(d$possible_undiagnosed))
for (v in c("insulin", "pills", "any_medication", "hba1c_controlled")) chk(sprintf("%s is NA whenever diagnosed != 1", v), all(is.na(d[[v]][d$diagnosed != 1])),
  sprintf("%d non-NA among diagnosed = 0", sum(!is.na(d[[v]][d$diagnosed != 1]))))
chk("borderline == 1 implies diagnosed == 0", all(d$diagnosed[d$borderline == 1] == 0))
chk("any_medication consistent with insulin/pills", all(d$any_medication[which(d$insulin == 1 | d$pills == 1)] == 1) && all(d$any_medication[which(d$insulin == 0 & d$pills == 0)] == 0))
chk("hba1c_controlled consistent with hba1c_pct", all(d$hba1c_controlled[d$diagnosed == 1] == as.integer(d$hba1c_pct[d$diagnosed == 1] < 7)))
chk("possible_undiagnosed consistent with diagnosed and hba1c_pct", all(d$possible_undiagnosed == as.integer(d$diagnosed == 0 & d$hba1c_pct >= 6.5)))

# wrangling-log accounting
lg <- readLines(here("documentation", "wrangling_log.md")); lg <- lg[grepl("^\\| [0-9]+ \\|", lg)]
p <- lapply(strsplit(lg, " \\| "), function(z) trimws(sub("^\\| |\\|$", "", z)))
st <- as.integer(vapply(p, `[`, "", 1)); bf <- as.integer(gsub(",", "", vapply(p, `[`, "", 4))); af <- as.integer(gsub(",", "", vapply(p, `[`, "", 5)))
chk("log has steps 1 to 19 once each", identical(st, 1:19), paste(length(st), "rows"))
chk("log: each step's rows before = previous step's rows after", all(bf[-1] == af[-length(af)]), "")
chk("log: starts at 11,933 and ends at the processed row count", bf[1] == 11933 && af[length(af)] == nrow(d), sprintf("%d -> %d vs %d rows", bf[1], af[length(af)], nrow(d)))
chk("log: only steps 2 and 3 remove rows (4,124 and 2,042)", identical(which(bf != af), c(2L, 3L)) && (bf - af)[2] == 4124 && (bf - af)[3] == 2042 && 11933 - sum(bf - af) == nrow(d))

# independent recomputation from raw
dm <- read_xpt(raw("DEMO_L.xpt")); gh <- read_xpt(raw("GHB_L.xpt")); dq <- read_xpt(raw("DIQ_L.xpt"))
f <- dm %>% filter(RIDAGEYR >= 20) %>% inner_join(gh %>% filter(!is.na(LBXGH)), by = "SEQN") %>% left_join(dq, by = "SEQN")
chk("raw recomputation: same people (SEQN set)", setequal(f$SEQN, d$seqn), sprintf("%d vs %d", nrow(f), nrow(d)))
n1 <- sum(f$DIQ010 == 1, na.rm = TRUE); nb <- sum(f$DIQ010 == 3, na.rm = TRUE)
chk("raw recomputation: diagnosed count", sum(d$diagnosed) == n1, sprintf("processed %d, raw %d", sum(d$diagnosed), n1))
chk("raw recomputation: share diagnosed", isTRUE(all.equal(mean(d$diagnosed), n1 / nrow(f))), sprintf("processed %.4f, raw %.4f", mean(d$diagnosed), n1 / nrow(f)))
chk("raw recomputation: borderline count", sum(d$borderline) == nb, sprintf("processed %d, raw %d", sum(d$borderline), nb))
dd <- f$DIQ010 %in% c(1)
chk("raw recomputation: insulin yes/no counts among diagnosed", sum(d$insulin == 1, na.rm = TRUE) == sum(f$DIQ050[dd] == 1, na.rm = TRUE) && sum(d$insulin == 0, na.rm = TRUE) == sum(f$DIQ050[dd] == 2, na.rm = TRUE))
chk("raw recomputation: pills yes/no counts among diagnosed", sum(d$pills == 1, na.rm = TRUE) == sum(f$DIQ070[dd] == 1, na.rm = TRUE) && sum(d$pills == 0, na.rm = TRUE) == sum(f$DIQ070[dd] == 2, na.rm = TRUE))
chk("raw recomputation: possible_undiagnosed count", sum(d$possible_undiagnosed) == sum(f$DIQ010 != 1 & f$LBXGH >= 6.5, na.rm = TRUE),
    sprintf("processed %d, raw %d", sum(d$possible_undiagnosed), sum(f$DIQ010 != 1 & f$LBXGH >= 6.5, na.rm = TRUE)))

print(res, right = FALSE, row.names = FALSE)
npass <- sum(res$Result == "PASS"); nfail <- sum(res$Result == "FAIL")
rep <- c("# Validation report", "", sprintf("Written by `scripts/04_validate.R` (checks only; no data changed). %d PASS, %d FAIL.", npass, nfail), "",
  "| Test | Result | Detail |", "|---|---|---|", paste0("| ", res$Test, " | ", res$Result, " | ", gsub("\\|", "/", res$Detail), " |"))
writeLines(rep, here("documentation", "validation_report.md"))
if (nfail > 0) stop(sprintf("VALIDATION FAILED: %d test(s): %s", nfail, paste(res$Test[res$Result == "FAIL"], collapse = "; ")), call. = FALSE)
message("All ", npass, " validation tests passed.")
