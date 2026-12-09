# 05_eda_tables.R -- Prompts 6.2 and 6.4: EDA summary tables (sub-questions 1-14 and row W) and the correlation heat map.
# Purpose : compute the table that answers each sub-question in documentation/eda_plan.md. Numbers only, no interpretation.
# Inputs  : data/processed/nhanes_diabetes_adults.rds (5,767 rows); documentation/correlation_screen.md (Part 2 screen, read-only)
# Outputs : output/tables/eda01_*.csv ... eda14_*.csv, edaW_weighted_vs_unweighted.csv;
#           output/figures/fig_corr_heatmap.png and .pdf (6.5 in wide);
#           documentation/eda_results.md (all tables as markdown, with counts and small-group flags)
# Conventions in every table:
#   n_group       = rows in the group;  n_denominator = rows with a non-missing value of the variable (the % denominator)
#   n_<name>      = rows with value 1;  share_<name> = n_<name> / n_denominator (unrounded, 0-1);  pct_<name> = 100 * share, 1 dp
#   flag_small_n  = TRUE when the denominator (or the group, for means/medians) has fewer than 30 rows
# 0/1 coding used in the correlation matrix (sub-question 14, Prompt 6.4):
#   diagnosed 1 = doctor told you have diabetes (borderline coded 0); female 1 = Female, 0 = Male;
#   insured 1 = Yes, 0 = No; usual care (usual_place_of_care) 1 = Yes, 0 = No. NA stays NA (pairwise complete observations).
suppressMessages({library(here); library(tidyverse)})
d <- readRDS(here("data", "processed", "nhanes_diabetes_adults.rds"))
stopifnot(nrow(d) == 5767)
tab_dir <- here("output", "tables"); dir.create(tab_dir, showWarnings = FALSE, recursive = TRUE)
dir.create(here("output", "figures"), showWarnings = FALSE, recursive = TRUE)

# ---------- derived analysis columns (in memory only; processed file is not changed) ----------
d <- d %>% mutate(
  age_group = cut(age_years, c(20, 30, 40, 50, 60, 70, 80, Inf), right = FALSE,
                  labels = c("20-29", "30-39", "40-49", "50-59", "60-69", "70-79", "80+")),
  bmi_category = cut(bmi, c(-Inf, 18.5, 25, 30, 35, 40, Inf), right = FALSE,
                     labels = c("<18.5", "18.5 to <25", "25 to <30", "30 to <35", "35 to <40", ">=40")),
  insured01 = as.integer(insured == "Yes"), usual_care01 = as.integer(usual_place_of_care == "Yes"),
  female01 = as.integer(sex == "Female"),
  not_reported = as.integer(income_band == "Not reported"))

# ---------- helpers ----------
gv <- function(x) { f <- if (is.factor(x)) x else factor(x)
  factor(ifelse(is.na(f), "Missing", as.character(f)), levels = c(levels(f), "Missing")) }
prop_by <- function(df, g, v, nm) {           # share with v == 1 within each level of g
  df %>% group_by(by_variable = g, level = gv(df[[g]])) %>%
    summarise(n_group = n(), n_denominator = sum(!is.na(.data[[v]])), n_event = sum(.data[[v]] == 1, na.rm = TRUE), .groups = "drop") %>%
    mutate(share = n_event / n_denominator, pct = round(100 * share, 1), flag_small_n = n_denominator < 30) %>%
    mutate(level = as.character(level)) %>%
    rename_with(~ c(paste0("n_", nm), paste0("share_", nm), paste0("pct_", nm)), c(n_event, share, pct))
}
prop_all <- function(df, v, nm) { df$all <- "All"; prop_by(df, "all", v, nm) %>% mutate(by_variable = "overall") }
prop_by2 <- function(df, g1, g2, v, nm) {     # two grouping variables
  df %>% group_by(g1 = gv(df[[g1]]), g2 = gv(df[[g2]])) %>%
    summarise(n_group = n(), n_denominator = sum(!is.na(.data[[v]])), n_event = sum(.data[[v]] == 1, na.rm = TRUE), .groups = "drop") %>%
    mutate(share = n_event / n_denominator, pct = round(100 * share, 1), flag_small_n = n_denominator < 30) %>%
    mutate(across(c(g1, g2), as.character)) %>% rename(!!g1 := g1, !!g2 := g2) %>%
    rename_with(~ c(paste0("n_", nm), paste0("share_", nm), paste0("pct_", nm)), c(n_event, share, pct))
}
num_by <- function(df, g, v) {                # distribution of numeric v within each level of g
  df %>% group_by(by_variable = g, level = gv(df[[g]])) %>%
    summarise(n_group = n(), n_nonmissing = sum(!is.na(.data[[v]])), mean = mean(.data[[v]], na.rm = TRUE),
              median = median(.data[[v]], na.rm = TRUE), q1 = quantile(.data[[v]], .25, na.rm = TRUE),
              q3 = quantile(.data[[v]], .75, na.rm = TRUE), min = min(.data[[v]], na.rm = TRUE),
              max = max(.data[[v]], na.rm = TRUE), .groups = "drop") %>%
    mutate(iqr = q3 - q1, flag_small_n = n_nonmissing < 30, level = as.character(level)) %>%
    relocate(iqr, .after = q3)
}
num_all <- function(df, v) { df$all <- "All"; num_by(df, "all", v) %>% mutate(by_variable = "overall") }
r_n <- function(x, y) { ok <- !is.na(x) & !is.na(y); tibble(r = cor(x[ok], y[ok]), n_pairwise = sum(ok)) }

md_out <- character()
md <- function(...) md_out <<- c(md_out, ...)
fmt <- function(x) ifelse(is.na(x), "NA", ifelse(is.numeric(x) & x != round(x), format(round(x, 3), nsmall = 0, trim = TRUE), format(x, trim = TRUE)))
md_table <- function(df) {
  df <- df %>% mutate(across(where(is.numeric), ~ ifelse(is.na(.x), "NA", ifelse(.x == round(.x), format(.x, trim = TRUE, scientific = FALSE), format(round(.x, 4), trim = TRUE, scientific = FALSE)))),
                      across(where(is.logical), as.character))
  c(paste0("| ", paste(names(df), collapse = " | "), " |"), paste0("|", paste(rep("---", ncol(df)), collapse = "|"), "|"),
    apply(df, 1, function(r) paste0("| ", paste(ifelse(is.na(r), "NA", r), collapse = " | "), " |")))
}
save_tab <- function(df, file, title, note = NULL) {
  write_csv(df, file.path(tab_dir, paste0(file, ".csv")), na = "NA")
  md("", paste0("### ", title), "", paste0("File: `output/tables/", file, ".csv`"), "")
  if (!is.null(note)) md(note, "")
  md(md_table(df))
  if ("flag_small_n" %in% names(df) && any(df$flag_small_n, na.rm = TRUE)) {
    fl <- df[which(df$flag_small_n), ]; keycols <- names(df)[1:(match("n_group", names(df)) - 1)]
    keycols <- keycols[keycols != "flag_small_n"]
    md("", paste0("Flagged small groups (n < 30): ", nrow(fl), " -- ",
      paste(apply(fl[, keycols, drop = FALSE], 1, paste, collapse = " / "), collapse = "; ")))
  } else if ("flag_small_n" %in% names(df)) md("", "Flagged small groups (n < 30): none")
  invisible(df)
}
md("# EDA results (Prompts 6.2 and 6.4)", "",
   "Generated by `scripts/05_eda_tables.R`. Numbers only; no interpretation. Rows: adults 20+ with an HbA1c result (N = 5,767) unless a table says otherwise.",
   "Column conventions: `n_group` = rows in the group; `n_denominator` = rows with a non-missing value (the denominator of the percentage); `n_<name>` = rows with value 1; `share_<name>` = unrounded share (0-1); `pct_<name>` = percentage (0-100, 1 dp); `flag_small_n` = TRUE when the denominator (or n for means/medians) is below 30. `level` = the group value (\"Missing\" = NA).",
   "",
   "0/1 coding used in the correlation matrix (sub-question 14): diagnosed 1 = doctor told you have diabetes (borderline coded 0); female 1 = Female, 0 = Male; insured 1 = Yes, 0 = No; usual care 1 = has a routine place for care (Yes), 0 = No; NA stays NA and each pair uses pairwise complete observations.",
   "",
   "Age groups: 20-29, 30-39, 40-49, 50-59, 60-69, 70-79, 80+ (age 80 is the top code, 80 or older). BMI categories: <18.5, 18.5 to <25, 25 to <30, 30 to <35, 35 to <40, >=40.")
sec <- function(t) md("", paste0("## ", t))

# ---------- 1 ----------
sec("Sub-question 1: HbA1c distribution")
s1 <- num_all(d, "hba1c_pct") %>% select(-by_variable, -level)
save_tab(s1, "eda01_hba1c_distribution", "1a. hba1c_pct summary (Glycohemoglobin, %)")
th <- tibble(threshold = c("hba1c_pct >= 5.7", "hba1c_pct >= 6.5"), n_group = nrow(d), n_denominator = sum(!is.na(d$hba1c_pct)),
             n_at_or_above = c(sum(d$hba1c_pct >= 5.7), sum(d$hba1c_pct >= 6.5))) %>%
  mutate(share_at_or_above = n_at_or_above / n_denominator, pct_at_or_above = round(100 * share_at_or_above, 1), flag_small_n = n_denominator < 30)
save_tab(th, "eda01_hba1c_thresholds", "1b. Share at or above HbA1c thresholds")

# ---------- 2 ----------
sec("Sub-question 2: diagnosed overall; age and BMI")
save_tab(prop_all(d, "diagnosed", "diagnosed") %>% select(-by_variable, -level), "eda02_diagnosed_overall", "2a. Doctor told you have diabetes (diagnosed = 1), overall")
s2 <- bind_rows(num_all(d, "age_years") %>% mutate(variable = "age_years"), num_all(d, "bmi") %>% mutate(variable = "bmi")) %>%
  select(variable, everything(), -by_variable, -level)
save_tab(s2, "eda02_age_bmi_summary", "2b. Age (years) and BMI (kg/m**2) summaries")

# ---------- 3, 4, 5, 6 ----------
sec("Sub-question 3: % diagnosed by income band")
save_tab(prop_by(d, "income_band", "diagnosed", "diagnosed") %>% select(-by_variable), "eda03_diagnosed_by_income", "3. % diagnosed by income_band")
sec("Sub-question 4: % diagnosed by race/ethnicity")
save_tab(prop_by(d, "race_ethnicity", "diagnosed", "diagnosed") %>% select(-by_variable), "eda04_diagnosed_by_race", "4. % diagnosed by race_ethnicity")
sec("Sub-question 5: % diagnosed by income band within race/ethnicity")
save_tab(prop_by2(d, "race_ethnicity", "income_band", "diagnosed", "diagnosed"), "eda05_diagnosed_income_by_race", "5. % diagnosed by income_band within race_ethnicity")
sec("Sub-question 6: % diagnosed by age group and income band")
save_tab(prop_by2(d, "age_group", "income_band", "diagnosed", "diagnosed"), "eda06_diagnosed_age_by_income", "6. % diagnosed by age group x income_band")
save_tab(prop_by(d, "age_group", "diagnosed", "diagnosed") %>% select(-by_variable), "eda06_diagnosed_by_age_group", "6b. % diagnosed by age group (all incomes), for reference")

# ---------- 7 ----------
sec("Sub-question 7: HbA1c with age and BMI")
c7 <- bind_rows(r_n(d$hba1c_pct, d$age_years) %>% mutate(pair = "hba1c_pct, age_years"), r_n(d$hba1c_pct, d$bmi) %>% mutate(pair = "hba1c_pct, bmi")) %>%
  select(pair, r, n_pairwise) %>% mutate(r_rounded = round(r, 2))
save_tab(c7, "eda07_hba1c_correlations", "7a. Pearson r of hba1c_pct (pairwise complete)")
save_tab(num_by(d, "age_group", "hba1c_pct") %>% select(-by_variable), "eda07_hba1c_by_age_decade", "7b. hba1c_pct by age decade")
save_tab(num_by(d, "bmi_category", "hba1c_pct") %>% select(-by_variable), "eda07_hba1c_by_bmi_category", "7c. hba1c_pct by BMI category (rows with BMI missing appear as Missing)")

# ---------- 8 ----------
sec("Sub-question 8: HbA1c by income band and race/ethnicity")
save_tab(bind_rows(num_by(d, "income_band", "hba1c_pct"), num_by(d, "race_ethnicity", "hba1c_pct")), "eda08_hba1c_by_income_race", "8. hba1c_pct by income_band and by race_ethnicity")

# ---------- 9 ----------
sec("Sub-question 9: treatment among the diagnosed")
dd <- d %>% filter(diagnosed == 1)
t9 <- bind_rows(
  bind_rows(prop_by(dd, "income_band", "any_medication", "any_medication"), prop_by(dd, "insured", "any_medication", "any_medication")) %>% mutate(outcome = "any_medication"),
  bind_rows(prop_by(dd, "income_band", "insulin", "insulin"), prop_by(dd, "insured", "insulin", "insulin")) %>% mutate(outcome = "insulin")) %>%
  mutate(pct = coalesce(pct_any_medication, pct_insulin), share = coalesce(share_any_medication, share_insulin), n_event = coalesce(n_any_medication, n_insulin)) %>%
  select(outcome, by_variable, level, n_group, n_denominator, n_event, share, pct, flag_small_n) %>%
  rename(n_treated = n_event, share_treated = share, pct_treated = pct)
save_tab(t9, "eda09_treatment_by_income_insurance", "9. Among diagnosed == 1: % taking any medication / insulin",
         paste0("Diagnosed rows: ", nrow(dd), ". n_group = diagnosed rows in the group; n_denominator = those with a non-missing answer."))

# ---------- 10 ----------
sec("Sub-question 10: HbA1c control among the diagnosed")
t10 <- bind_rows(prop_by(dd, "income_band", "hba1c_controlled", "controlled"), prop_by(dd, "race_ethnicity", "hba1c_controlled", "controlled"),
                 prop_by(dd, "insured", "hba1c_controlled", "controlled"))
save_tab(t10, "eda10_controlled_by_group", "10. Among diagnosed == 1: % hba1c_controlled (HbA1c < 7)")

# ---------- 11 ----------
sec("Sub-question 11: access to care")
t11a <- bind_rows(prop_by(d, "income_band", "insured01", "insured") %>% mutate(outcome = "insured = Yes"),
                  prop_by(d, "income_band", "usual_care01", "usual_care") %>% mutate(outcome = "usual_place_of_care = Yes") %>%
                    rename(n_insured = n_usual_care, share_insured = share_usual_care, pct_insured = pct_usual_care)) %>%
  select(outcome, level, n_group, n_denominator, n_yes = n_insured, share_yes = share_insured, pct_yes = pct_insured, flag_small_n)
save_tab(t11a, "eda11_access_by_income", "11a. % insured and % with a usual place of care, by income_band")
t11b <- bind_rows(prop_by(d, "insured", "diagnosed", "diagnosed"), prop_by(d, "usual_place_of_care", "diagnosed", "diagnosed"))
save_tab(t11b, "eda11_diagnosed_by_access", "11b. % diagnosed by insured and by usual_place_of_care")

# ---------- 12 ----------
sec("Sub-question 12: possible undiagnosed diabetes")
pu <- function(df, g) {
  df$all <- "All"; if (g == "all") g <- "all"
  df %>% group_by(by_variable = g, level = gv(df[[g]])) %>%
    summarise(n_group_all = n(), n_possible_undiagnosed = sum(possible_undiagnosed == 1), n_not_diagnosed = sum(diagnosed == 0), .groups = "drop") %>%
    mutate(share_of_all_rows = n_possible_undiagnosed / n_group_all, pct_of_all_rows = round(100 * share_of_all_rows, 1),
           share_of_not_diagnosed = n_possible_undiagnosed / n_not_diagnosed, pct_of_not_diagnosed = round(100 * share_of_not_diagnosed, 1),
           flag_small_n = n_group_all < 30 | n_not_diagnosed < 30, level = as.character(level))
}
t12 <- bind_rows(pu(d, "all") %>% mutate(by_variable = "overall"), pu(d, "income_band"), pu(d, "race_ethnicity"))
save_tab(t12, "eda12_possible_undiagnosed", "12. possible_undiagnosed: % of all rows in group and % of not-diagnosed rows in group")

# ---------- 13 ----------
sec("Sub-question 13: income 'Not reported'")
t13a <- bind_rows(prop_all(d, "not_reported", "not_reported"), prop_by(d, "race_ethnicity", "not_reported", "not_reported"), prop_by(d, "age_group", "not_reported", "not_reported"))
save_tab(t13a, "eda13_not_reported_share", "13a. Share with income_band == Not reported")
d$income_reported <- factor(ifelse(d$income_band == "Not reported", "Not reported", "Reported (any band)"), levels = c("Not reported", "Reported (any band)"))
save_tab(prop_by(d, "income_reported", "diagnosed", "diagnosed") %>% select(-by_variable), "eda13_diagnosed_reported_vs_not", "13b. % diagnosed: Not reported vs reported")

# ---------- 14 ----------
sec("Sub-question 14: correlation matrix")
cv <- c(age_years = "age_years", bmi = "bmi", income_poverty_ratio = "income_poverty_ratio", hba1c_pct = "hba1c_pct",
        diagnosed = "diagnosed", female = "female01", insured = "insured01", usual_care = "usual_care01")
m <- d %>% transmute(!!!setNames(lapply(cv, as.name), names(cv)))
R <- cor(m, use = "pairwise.complete.obs"); N <- crossprod(!is.na(as.matrix(m)))
save_tab(bind_cols(variable = rownames(R), as_tibble(round(R, 2))), "eda14_correlation_matrix", "14a. Pearson correlation matrix (2 dp, pairwise complete)",
         "Coding: diagnosed 1 = doctor told you have diabetes; female 1 = female; insured 1 = Yes; usual_care 1 = has routine place of care (Yes).")
save_tab(bind_cols(variable = rownames(N), as_tibble(N)), "eda14_pairwise_n_matrix", "14b. Pairwise n for each cell of the matrix")
pairs <- as_tibble(which(upper.tri(R), arr.ind = TRUE)) %>%
  transmute(variable_1 = rownames(R)[row], variable_2 = colnames(R)[col], r = R[cbind(row, col)], r_rounded = round(r, 2), n_pairwise = N[cbind(row, col)]) %>%
  mutate(flag_small_n = n_pairwise < 30)
save_tab(pairs, "eda14_correlation_pairs", "14c. Long table of the 28 variable pairs")
strong <- pairs %>% filter(abs(r) >= 0.2) %>% arrange(desc(abs(r)))
save_tab(strong, "eda14_pairs_abs_r_ge_0.2", "14d. Pairs with |r| >= 0.2, strongest first")

# ---------- W ----------
sec("Row W: weighted vs unweighted % diagnosed (point estimates only)")
wrow <- function(df, g, lev) tibble(by_variable = g, level = lev, n_group = nrow(df), n_diagnosed = sum(df$diagnosed),
  share_unweighted = mean(df$diagnosed), pct_unweighted = round(100 * share_unweighted, 1),
  sum_weights = sum(df$wt_phlebotomy), share_weighted = weighted.mean(df$diagnosed, df$wt_phlebotomy),
  pct_weighted = round(100 * share_weighted, 1), flag_small_n = nrow(df) < 30)
tw <- bind_rows(wrow(d, "overall", "All"),
  map_dfr(levels(d$income_band), ~ wrow(filter(d, income_band == .x), "income_band", .x)),
  map_dfr(levels(d$race_ethnicity), ~ wrow(filter(d, race_ethnicity == .x), "race_ethnicity", .x)))
save_tab(tw, "edaW_weighted_vs_unweighted", "W. % diagnosed, unweighted vs weighted (wt_phlebotomy, weighted.mean); no standard errors")

# ---------- comparison with Part 2 screen ----------
sec("Comparison with the Part 2 screen (documentation/correlation_screen.md)")
sl <- readLines(here("documentation", "correlation_screen.md"))
a <- grep("^## Correlation matrix", sl) + 1; b <- grep("^## Pairwise N", sl) - 1
tl <- sl[a:b]; tl <- tl[grepl("^\\|", tl)]
cells <- lapply(tl, function(x) trimws(strsplit(x, "\\|")[[1]][-1]))
hdr <- cells[[1]]; sc <- do.call(rbind, cells[-(1:2)]); rownames(sc) <- sc[, 1]; sc <- sc[, -1]; colnames(sc) <- hdr[-1]
mapn <- c(hba1c_pct = "LBXGH", diagnosed = "diagnosed", age_years = "RIDAGEYR", income_poverty_ratio = "INDFMPIR", bmi = "BMXBMI",
          female = "female", insured = "insured", usual_care = "routine_place")
cmp <- pairs %>% mutate(r_screen = as.numeric(mapply(function(x, y) sc[mapn[[x]], mapn[[y]]], variable_1, variable_2)),
  r_now_2dp = round(r, 2), difference = round(r_now_2dp - r_screen, 2), abs_difference = abs(difference),
  step_responsible = case_when(
    abs_difference <= 0.05 ~ "",
    (variable_1 == "diagnosed" | variable_2 == "diagnosed") & (variable_1 == "usual_care" | variable_2 == "usual_care") ~ "plan step 15 (borderline coded 0) and plan step 8 (more than one place coded Yes)",
    variable_1 == "diagnosed" | variable_2 == "diagnosed" ~ "plan step 15 (borderline coded 0: 213 rows move from missing to diagnosed = 0)",
    variable_1 == "usual_care" | variable_2 == "usual_care" ~ "plan step 8 (more than one place coded Yes)",
    TRUE ~ "none identified")) %>%
  select(variable_1, variable_2, r_screen, r_now_2dp, difference, abs_difference, n_pairwise_now = n_pairwise, step_responsible)
write_csv(cmp, file.path(tab_dir, "eda14_vs_screen_comparison.csv"), na = "NA")
md("", "File: `output/tables/eda14_vs_screen_comparison.csv` (all 28 pairs). Screen coding differences: the screen set borderline (213 rows) and HUQ030 = 3 (more than one place) to missing; the cleaned data code borderline as diagnosed = 0 and \"more than one place\" as Yes.", "",
   paste0("Pairs whose r changed by more than 0.05: ", sum(cmp$abs_difference > 0.05, na.rm = TRUE), " of ", nrow(cmp)), "")
big <- cmp %>% filter(abs_difference > 0.05) %>% arrange(desc(abs_difference))
md(if (nrow(big)) md_table(big) else paste0("None (largest absolute change: ", max(cmp$abs_difference), ")."))
md("", "All pairs, screen vs now:", "", md_table(cmp))

# ---------- heat map (Prompt 6.4) ----------
lab <- c(age_years = "Age at screening (years)", bmi = "Body mass index (kg/m2)", income_poverty_ratio = "Ratio of family income to poverty",
         hba1c_pct = "Glycohemoglobin, HbA1c (%)", diagnosed = "Doctor told you have diabetes (1 = yes)", female = "Female (1 = female)",
         insured = "Covered by health insurance (1 = yes)", usual_care = "Has a routine place for healthcare (1 = yes)")
long <- as_tibble(as.data.frame(as.table(R), responseName = "r")) %>% rename(v1 = Var1, v2 = Var2) %>%
  mutate(v1 = factor(v1, levels = names(cv)), v2 = factor(v2, levels = rev(names(cv))), text = sprintf("%.2f", r))
# Styled with the shared project theme; title read from documentation/figure_titles.csv (student-approved).
source(here("scripts", "00_style.R"))
hm_t <- readr::read_csv(here("documentation", "figure_titles.csv"), show_col_types = FALSE) %>% filter(figure == "fig_corr_heatmap")
if (nrow(hm_t) != 1) stop("documentation/figure_titles.csv needs one row for fig_corr_heatmap")
lab_short <- c(age_years = "Age (years)", bmi = "BMI (kg/m2)", income_poverty_ratio = "Income-to-poverty ratio",
               hba1c_pct = "HbA1c (%)", diagnosed = "Diagnosed (1 = yes)", female = "Female (1 = yes)",
               insured = "Insured (1 = yes)", usual_care = "Usual place of care (1 = yes)")
p <- ggplot(long, aes(v1, v2, fill = r)) + geom_tile(colour = "white", linewidth = 0.6) +
  geom_text(aes(label = text, colour = abs(r) > 0.6), size = 3.3, show.legend = FALSE) +
  scale_colour_manual(values = c("FALSE" = "grey15", "TRUE" = "white")) +
  scale_fill_gradient2(low = "#2166AC", mid = "white", high = "#B35806", midpoint = 0, limits = c(-1, 1), name = "Pearson r") +
  scale_x_discrete(labels = function(x) lab_short[x]) +
  scale_y_discrete(labels = function(x) lab_short[x]) +
  coord_fixed() +
  labs(title = str_wrap(hm_t$title, 60), subtitle = if (is.na(hm_t$subtitle)) NULL else str_wrap(hm_t$subtitle, 80), x = NULL, y = NULL,
       caption = str_wrap("Source: CDC NHANES, August 2021 to August 2023; adults 20 and older with an HbA1c result (N = 5,767); pairwise complete observations, n = 4,960 to 5,767 per pair. 0/1 variables are coded as labeled.", 95)) +
  theme_project(base_size = 11) +
  theme(panel.grid = element_blank(), axis.text.x = element_text(size = 9.5, angle = 40, hjust = 1, vjust = 1), axis.text.y = element_text(size = 9.5),
        legend.key.height = unit(1.1, "cm"))
ggsave(here("output", "figures", "fig_corr_heatmap.png"), p, width = 6.5, height = 6.6, dpi = 300, bg = "white")
ggsave(here("output", "figures", "fig_corr_heatmap.pdf"), p, width = 6.5, height = 6.6, bg = "white", device = function(file, width, height, ...) grDevices::pdf(file, width = width, height = height, encoding = "WinAnsi.enc"))
md("", "## Heat map", "", "Saved: `output/figures/fig_corr_heatmap.png` and `.pdf` (6.5 in wide). Title from documentation/figure_titles.csv.")

writeLines(md_out, here("documentation", "eda_results.md"))
message("05_eda_tables.R: wrote ", length(list.files(tab_dir, "^eda.*csv$")), " tables, heat map, documentation/eda_results.md")
