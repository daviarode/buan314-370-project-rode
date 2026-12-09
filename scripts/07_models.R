# 07_models.R
# Purpose: Fit the two ordinary least squares models chosen in documentation/model_plan.md
#   M1 (regression):      hba1c_pct ~ age_years + bmi + income_band + race_ethnicity
#   M2 (classification):  diagnosed ~ same predictors, as a linear probability model (OLS on a 0/1 outcome)
#   All rows of the processed data, no split, no variable selection, no transformations.
#   Reference categories: income_band = "3.5 and above"; race_ethnicity = "Non-Hispanic White"
#   (set on a copy inside this script; saved data are unchanged).
# Inputs:  data/processed/nhanes_diabetes_adults.rds
# Outputs: output/tables/model1_estimates.csv, model2_estimates.csv, model_fit.csv,
#          model2_classification.csv, model_equations.txt, model_scenarios.csv, model_handcheck.csv
#          output/figures/fig_m1_pred_vs_actual, fig_m1_resid_vs_pred, fig_m2_pred_prob_by_actual (.png and .pdf)
#          documentation/model_results.md (numbers only, no interpretation)
# Run from the project root:  Rscript scripts/07_models.R

suppressPackageStartupMessages({
  library(here); library(dplyr); library(tidyr); library(ggplot2); library(readr); library(tibble)
})

dir.create(here("output", "tables"), recursive = TRUE, showWarnings = FALSE)
dir.create(here("output", "figures"), recursive = TRUE, showWarnings = FALSE)

# ---- minimal theme (to be replaced by scripts/00_style.R when it is wired in) ----
theme_course <- theme_minimal(base_size = 12) +
  theme(plot.background  = element_rect(fill = "white", colour = NA),
        panel.background = element_rect(fill = "white", colour = NA),
        panel.grid.major = element_line(colour = "grey88", linewidth = 0.3),
        panel.grid.minor = element_blank(),
        plot.title   = element_text(face = "bold", size = 13),
        plot.caption = element_text(colour = "grey35", size = 9, hjust = 0),
        strip.text   = element_text(face = "bold"))
col_pt <- "#2F5D8A"

save_fig <- function(p, name, height) {
  ggsave(here("output", "figures", paste0(name, ".png")), p, width = 6.5, height = height,
         dpi = 300, bg = "white")
  ggsave(here("output", "figures", paste0(name, ".pdf")), p, width = 6.5, height = height,
         device = function(file, ...) pdf(file, ..., encoding = "WinAnsi.enc"))
}

# ---- data ----
dat <- readRDS(here("data", "processed", "nhanes_diabetes_adults.rds"))
dat <- dat |>
  mutate(income_band    = relevel(factor(income_band), ref = "3.5 and above"),
         race_ethnicity = relevel(factor(race_ethnicity), ref = "Non-Hispanic White"))

predictors <- c("age_years", "bmi", "income_band", "race_ethnicity")
f1 <- hba1c_pct ~ age_years + bmi + income_band + race_ethnicity
f2 <- diagnosed ~ age_years + bmi + income_band + race_ethnicity

m1 <- lm(f1, data = dat)
m2 <- lm(f2, data = dat)

# rows actually used (same for both models)
used_idx <- as.integer(names(residuals(m1)))
stopifnot(identical(used_idx, as.integer(names(residuals(m2)))))
du <- dat[used_idx, ]
n_used <- nrow(du)
n_all  <- nrow(dat)
cap <- sprintf("Source: CDC NHANES Aug 2021–Aug 2023; adults 20+ with HbA1c and BMI (N = %s)",
               format(n_used, big.mark = ","))

# rows left out and the variable responsible
na_counts <- sapply(c("hba1c_pct", "diagnosed", predictors), function(v) sum(is.na(dat[[v]])))
left_out_cause <- paste0(names(na_counts)[na_counts > 0], " (", na_counts[na_counts > 0], ")", collapse = "; ")
stopifnot(n_all - n_used == sum(!complete.cases(dat[, c("hba1c_pct", "diagnosed", predictors)])))

# ---- readable labels ----
term_label <- function(t) {
  dplyr::case_when(
    t == "(Intercept)" ~ "Intercept",
    t == "age_years"   ~ "Age (per year)",
    t == "bmi"         ~ "BMI (per kg/m2)",
    startsWith(t, "income_band")    ~ paste0("Income band: ", sub("^income_band", "", t), " (vs 3.5 and above)"),
    startsWith(t, "race_ethnicity") ~ paste0("Race/ethnicity: ", sub("^race_ethnicity", "", t), " (vs Non-Hispanic White)"),
    TRUE ~ t)
}
estimates <- function(m) {
  s <- summary(m)$coefficients
  ci <- confint(m)
  tibble(term = rownames(s), label = term_label(rownames(s)),
         estimate = s[, 1], std.error = s[, 2], t = s[, 3], p.value = s[, 4],
         ci_low = ci[, 1], ci_high = ci[, 2])
}
est1 <- estimates(m1); est2 <- estimates(m2)
write_csv(est1, here("output", "tables", "model1_estimates.csv"))
write_csv(est2, here("output", "tables", "model2_estimates.csv"))

# ---- fit ----
p1 <- fitted(m1); p2 <- fitted(m2)
y1 <- du$hba1c_pct; y2 <- du$diagnosed
rmse1 <- sqrt(mean((y1 - p1)^2))
fit <- tibble(
  model = c("M1: HbA1c (OLS)", "M2: diagnosed (linear probability)"),
  n_used = n_used, rows_left_out = n_all - n_used, left_out_cause = left_out_cause,
  r_squared = c(summary(m1)$r.squared, summary(m2)$r.squared),
  adj_r_squared = c(summary(m1)$adj.r.squared, summary(m2)$adj.r.squared),
  rmse_hba1c_pct_points = c(rmse1, NA),
  min_pred = c(NA, min(p2)), max_pred = c(NA, max(p2)),
  n_pred_below_0 = c(NA, sum(p2 < 0)), share_pred_below_0 = c(NA, mean(p2 < 0)),
  n_pred_above_1 = c(NA, sum(p2 > 1)), share_pred_above_1 = c(NA, mean(p2 > 1)),
  mean_pred_prob = c(NA, mean(p2)), share_actual_yes = c(NA, mean(y2)),
  mean_pred_equals_share_yes = c(NA, isTRUE(all.equal(mean(p2), mean(y2), tolerance = 1e-10)))
)
write_csv(fit, here("output", "tables", "model_fit.csv"))

# ---- classification (cutoff 0.5) ----
pred_yes <- p2 >= 0.5
cm <- table(actual = factor(ifelse(y2 == 1, "yes", "no"), levels = c("no", "yes")),
            predicted = factor(ifelse(pred_yes, "yes", "no"), levels = c("no", "yes")))
acc <- sum(diag(cm)) / sum(cm)
majority_label <- names(which.max(table(y2)))
base_acc <- max(table(y2)) / length(y2)
class_tbl <- tibble(
  measure = c("actual no, predicted no", "actual no, predicted yes",
              "actual yes, predicted no", "actual yes, predicted yes",
              "total rows", "share classified correctly (cutoff 0.5)",
              "share correct always guessing majority category (no)"),
  value = c(cm["no", "no"], cm["no", "yes"], cm["yes", "no"], cm["yes", "yes"],
            sum(cm), acc, base_acc))
stopifnot(majority_label == "0")
write_csv(class_tbl, here("output", "tables", "model2_classification.csv"))

# ---- equations ----
equation <- function(m, lhs) {
  b <- coef(m); lab <- term_label(names(b))
  parts <- vapply(seq_along(b)[-1], function(i)
    sprintf("%s %.3f x [%s]", ifelse(b[i] < 0, "-", "+"), abs(b[i]), lab[i]), character(1))
  paste0(lhs, " = ", sprintf("%.3f", b[1]), "\n    ", paste(parts, collapse = "\n    "))
}
eq1 <- equation(m1, "Predicted HbA1c (%)")
eq2 <- equation(m2, "Predicted probability of a diabetes diagnosis")
writeLines(c(
  "Fitted equations (estimates rounded to 3 decimals). Each [bracketed] term is the variable value;",
  "for category terms it is 1 if the person is in that category and 0 otherwise.",
  "", sprintf("Model 1 (OLS, N = %d)", n_used), eq1, "",
  sprintf("Model 2 (linear probability model, N = %d)", n_used), eq2),
  here("output", "tables", "model_equations.txt"))

# ---- scenarios ----
scen <- tibble(
  case = 1:3, age_years = c(55, 55, 35), bmi = c(32, 32, 24),
  income_band = factor(c("Below 1.3", "3.5 and above", "1.3 to under 3.5"), levels = levels(dat$income_band)),
  race_ethnicity = factor(c("Non-Hispanic Black", "Non-Hispanic White", "Mexican American"),
                          levels = levels(dat$race_ethnicity)))
rng <- function(v) range(du[[v]])
scen <- scen |>
  mutate(pred_hba1c_pct = unname(predict(m1, newdata = scen)),
         pred_probability = unname(predict(m2, newdata = scen)),
         age_in_observed_range = age_years >= rng("age_years")[1] & age_years <= rng("age_years")[2],
         bmi_in_observed_range = bmi >= rng("bmi")[1] & bmi <= rng("bmi")[2],
         income_band_observed = as.character(income_band) %in% as.character(du$income_band),
         race_observed = as.character(race_ethnicity) %in% as.character(du$race_ethnicity),
         extrapolation_flag = ifelse(age_in_observed_range & bmi_in_observed_range &
                                       income_band_observed & race_observed,
                                     "none (all predictor values inside observed range)",
                                     "OUTSIDE observed range"),
         prob_outside_0_1 = pred_probability < 0 | pred_probability > 1)
# group sizes behind each category used (rows used)
scen$n_rows_income_band <- as.integer(table(du$income_band)[as.character(scen$income_band)])
scen$n_rows_race        <- as.integer(table(du$race_ethnicity)[as.character(scen$race_ethnicity)])
scen_out <- scen |> mutate(across(c(income_band, race_ethnicity), as.character))
write_csv(scen_out, here("output", "tables", "model_scenarios.csv"))

# ---- hand check ----
set.seed(314)
pick <- sample(seq_len(n_used), 3)
manual_pred <- function(m, row) {
  b <- coef(m); x <- sapply(names(b), function(t) {
    if (t == "(Intercept)") 1
    else if (t %in% c("age_years", "bmi")) row[[t]]
    else if (startsWith(t, "income_band")) as.numeric(as.character(row$income_band) == sub("^income_band", "", t))
    else as.numeric(as.character(row$race_ethnicity) == sub("^race_ethnicity", "", t))
  })
  terms <- b * x
  keep <- x != 0
  list(value = sum(terms),
       formula = paste(sprintf("%.6f*%g", b[keep], x[keep]), collapse = " + "))
}
hc <- bind_rows(lapply(seq_along(pick), function(k) {
  i <- pick[k]; row <- du[i, ]
  bind_rows(lapply(c("M1", "M2"), function(mn) {
    m <- if (mn == "M1") m1 else m2
    mp <- manual_pred(m, row)
    lmp <- unname(predict(m, newdata = row))
    tibble(sample_no = k, row_in_processed_data = used_idx[i], model = mn,
           age_years = row$age_years, bmi = row$bmi,
           income_band = as.character(row$income_band), race_ethnicity = as.character(row$race_ethnicity),
           coefficients_times_values = mp$formula,
           sum_of_terms_by_hand = mp$value, lm_prediction = lmp,
           actual = if (mn == "M1") row$hba1c_pct else row$diagnosed,
           abs_difference = abs(mp$value - lmp), match_1e8 = abs(mp$value - lmp) < 1e-8)
  }))
}))
stopifnot(all(hc$match_1e8))
write_csv(hc, here("output", "tables", "model_handcheck.csv"))

# ---- figures ----
d1 <- tibble(pred = p1, actual = y1, resid = residuals(m1))
fig1 <- ggplot(d1, aes(pred, actual)) +
  geom_point(alpha = 0.2, size = 1, colour = col_pt) +
  geom_abline(slope = 1, intercept = 0, colour = "grey25", linetype = "dashed") +
  labs(title = "Model 1: predicted vs actual HbA1c",
       x = "Predicted HbA1c (%)", y = "Actual HbA1c (%)", caption = cap) +
  theme_course
save_fig(fig1, "fig_m1_pred_vs_actual", 5)

fig2 <- ggplot(d1, aes(pred, resid)) +
  geom_point(alpha = 0.2, size = 1, colour = col_pt) +
  geom_hline(yintercept = 0, colour = "grey25", linetype = "dashed") +
  labs(title = "Model 1: residuals vs predicted HbA1c",
       x = "Predicted HbA1c (%)", y = "Residual (actual minus predicted, % points)", caption = cap) +
  theme_course
save_fig(fig2, "fig_m1_resid_vs_pred", 5)

d2 <- tibble(pred = p2,
             actual = factor(ifelse(y2 == 1, "Actual: diagnosed (yes)", "Actual: not diagnosed (no)"),
                             levels = c("Actual: not diagnosed (no)", "Actual: diagnosed (yes)")))
lo <- min(0, floor(min(p2) * 10) / 10); hi <- max(1, ceiling(max(p2) * 10) / 10)
fig3 <- ggplot(d2, aes(pred, group = actual)) +
  geom_histogram(aes(y = after_stat(density * 0.05)), binwidth = 0.05, boundary = 0,
                 fill = col_pt, colour = "white", alpha = 0.9) +
  geom_vline(xintercept = c(0, 1), colour = "grey25") +
  geom_vline(xintercept = 0.5, colour = "grey25", linetype = "dashed") +
  facet_wrap(~ actual, ncol = 1) +
  scale_x_continuous(breaks = c(0, 0.25, 0.5, 0.75, 1), limits = c(lo - 0.05, hi + 0.05)) +
  scale_y_continuous(labels = scales::percent_format(accuracy = 1)) +
  labs(title = "Model 2: predicted probability of diagnosis, by actual status",
       subtitle = "Lines mark 0, 0.5 (classification cutoff) and 1",
       x = "Predicted probability", y = "Share of rows in group", caption = cap) +
  theme_course
save_fig(fig3, "fig_m2_pred_prob_by_actual", 5.5)

# ---- documentation/model_results.md (numbers only) ----
md_table <- function(df, digits = 4) {
  df[] <- lapply(df, function(col) {
    if (is.numeric(col) && all(col == round(col), na.rm = TRUE)) formatC(col, format = "d", big.mark = "")
    else if (is.numeric(col)) formatC(col, format = "f", digits = digits)
    else as.character(col)
  })
  df[is.na(df)] <- ""
  paste(c(paste0("| ", paste(names(df), collapse = " | "), " |"),
          paste0("|", paste(rep("---", ncol(df)), collapse = "|"), "|"),
          apply(df, 1, function(r) paste0("| ", paste(r, collapse = " | "), " |"))), collapse = "\n")
}
est_md <- function(e) md_table(e |> transmute(Term = label, Estimate = estimate, `Std. error` = std.error,
                                              t = t, `p-value` = signif(p.value, 3),
                                              `95% CI low` = ci_low, `95% CI high` = ci_high), 4)

# expected vs observed signs (expected signs from documentation/model_plan.md)
expected <- tribble(
  ~term, ~predictor, ~exp,
  "age_years", "Age (per year)", "+",
  "bmi", "BMI (per kg/m2)", "+",
  "income_bandBelow 1.3", "Income: Below 1.3 vs 3.5 and above", "+",
  "income_band1.3 to under 3.5", "Income: 1.3 to under 3.5 vs 3.5 and above", "+",
  "income_bandNot reported", "Income: Not reported vs 3.5 and above", "none stated",
  "race_ethnicityMexican American", "Race/ethnicity: Mexican American vs Non-Hispanic White", "+",
  "race_ethnicityOther Hispanic", "Race/ethnicity: Other Hispanic vs Non-Hispanic White", "+",
  "race_ethnicityNon-Hispanic Black", "Race/ethnicity: Non-Hispanic Black vs Non-Hispanic White", "+",
  "race_ethnicityNon-Hispanic Asian", "Race/ethnicity: Non-Hispanic Asian vs Non-Hispanic White", "+",
  "race_ethnicityOther Race - Including Multi-Racial", "Race/ethnicity: Other Race - Including Multi-Racial vs Non-Hispanic White", "+")
sign_tbl <- function(e) {
  expected |> left_join(e |> select(term, estimate), by = "term") |>
    mutate(obs = ifelse(estimate > 0, "+", "-")) |>
    transmute(Predictor = predictor, Expected = exp, `Observed sign` = obs,
              `Matches?` = ifelse(exp == "none stated", "n/a (no expectation recorded)",
                                  ifelse(exp == obs, "yes", "no")))
}
signs1 <- sign_tbl(est1); signs2 <- sign_tbl(est2)
stopifnot(!anyNA(signs1$`Observed sign`), nrow(signs1) == nrow(est1) - 1)

fit_long <- tibble(
  Measure = c("Rows in processed data", "Rows used", "Rows left out (missing value)", "Variable causing the missing rows",
              "R-squared", "Adjusted R-squared", "RMSE (HbA1c percentage points)"),
  `M1: HbA1c` = c(n_all, n_used, n_all - n_used, left_out_cause,
                  sprintf("%.4f", fit$r_squared[1]), sprintf("%.4f", fit$adj_r_squared[1]), sprintf("%.4f", rmse1)),
  `M2: diagnosed (LPM)` = c(n_all, n_used, n_all - n_used, left_out_cause,
                            sprintf("%.4f", fit$r_squared[2]), sprintf("%.4f", fit$adj_r_squared[2]), "n/a"))
lpm <- tibble(
  Measure = c("Minimum predicted probability", "Maximum predicted probability",
              "Predictions below 0 (count; share of rows used)", "Predictions above 1 (count; share of rows used)",
              "Mean predicted probability", "Share of rows with diagnosed = 1",
              "Difference (mean predicted minus share yes)"),
  Value = c(sprintf("%.4f", min(p2)), sprintf("%.4f", max(p2)),
            sprintf("%d; %.2f%%", sum(p2 < 0), 100 * mean(p2 < 0)),
            sprintf("%d; %.2f%%", sum(p2 > 1), 100 * mean(p2 > 1)),
            sprintf("%.10f", mean(p2)), sprintf("%.10f", mean(y2)), sprintf("%.2e", mean(p2) - mean(y2))))
cls <- tibble(Actual = c("No", "Yes"),
              `Predicted no (< 0.5)` = c(cm["no", "no"], cm["yes", "no"]),
              `Predicted yes (>= 0.5)` = c(cm["no", "yes"], cm["yes", "yes"]),
              `Total` = c(sum(cm["no", ]), sum(cm["yes", ])))
cls_sum <- tibble(Measure = c("Share classified correctly (cutoff 0.5)", "Share correct always guessing the majority category (no)"),
                  Value = sprintf("%.4f (%d of %d)", c(acc, base_acc), c(sum(diag(cm)), max(table(y2))), n_used))
scen_md <- scen |>
  transmute(Case = case, Age = age_years, BMI = bmi, `Income band` = as.character(income_band),
            `Race/ethnicity` = as.character(race_ethnicity),
            `Pred. HbA1c (%)` = sprintf("%.3f", pred_hba1c_pct),
            `Pred. probability` = sprintf("%.3f", pred_probability),
            `Income band rows` = n_rows_income_band, `Race group rows` = n_rows_race,
            `Range flag` = extrapolation_flag)
rng_tbl <- tibble(Variable = c("age_years", "bmi"),
                  Min = c(rng("age_years")[1], rng("bmi")[1]), Max = c(rng("age_years")[2], rng("bmi")[2]))
hc_md <- hc |> transmute(Sample = sample_no, `Row in data` = row_in_processed_data, Model = model,
                         Age = age_years, BMI = bmi, `Income band` = income_band, Race = race_ethnicity,
                         `Terms (coefficient x value)` = coefficients_times_values,
                         `Sum by hand` = sprintf("%.8f", sum_of_terms_by_hand),
                         `lm() prediction` = sprintf("%.8f", lm_prediction),
                         Actual = sprintf("%g", actual), `Match within 1e-8?` = ifelse(match_1e8, "yes", "no"))
oor <- tibble(Check = c("M2 predictions below 0", "M2 predictions above 1", "M2 predictions outside [0, 1]"),
              Count = c(sum(p2 < 0), sum(p2 > 1), sum(p2 < 0 | p2 > 1)),
              `Share of rows used` = sprintf("%.2f%%", 100 * c(mean(p2 < 0), mean(p2 > 1), mean(p2 < 0 | p2 > 1))))

md <- c(
  "# Model results (numbers only)", "",
  sprintf("Written by `scripts/07_models.R`. Source: `data/processed/nhanes_diabetes_adults.rds`. OLS via `lm()`, all rows with complete predictor values (N = %s), no split, no selection, no transformations. Reference categories: income band = 3.5 and above; race/ethnicity = Non-Hispanic White. Unrounded values are in the CSV files in `output/tables/`; this file shows 4 decimals unless stated.", format(n_used, big.mark = ",")), "",
  "## Fitted equations (3 decimals; also in `output/tables/model_equations.txt`)", "",
  "```", sprintf("Model 1 (OLS, N = %d)", n_used), eq1, "", sprintf("Model 2 (linear probability model, N = %d)", n_used), eq2, "```", "",
  "## Model 1 estimates (outcome: HbA1c, %)", "", "File: `output/tables/model1_estimates.csv`", "", est_md(est1), "",
  "## Model 2 estimates (outcome: diagnosed, 0/1)", "", "File: `output/tables/model2_estimates.csv`", "", est_md(est2), "",
  "## Fit", "", "File: `output/tables/model_fit.csv`", "", md_table(fit_long), "",
  "### Model 2 predicted probabilities", "", md_table(lpm), "",
  "### Out-of-range predictions (Model 2)", "", md_table(oor), "",
  "## Model 2 classification at cutoff 0.5", "", "File: `output/tables/model2_classification.csv`", "", md_table(cls), "", md_table(cls_sum), "",
  "## Scenario predictions", "", "File: `output/tables/model_scenarios.csv`. Observed range is taken from the rows used.", "",
  md_table(rng_tbl, 1), "", md_table(scen_md), "",
  "## Hand check (3 sampled rows, `set.seed(314)`; indices sampled from the rows used)", "",
  "File: `output/tables/model_handcheck.csv`", "", md_table(hc_md), "",
  "## Expected vs observed sign: Model 1 (HbA1c)", "", md_table(signs1), "",
  "## Expected vs observed sign: Model 2 (diagnosed)", "", md_table(signs2), "",
  "Expected signs are from `documentation/model_plan.md` (recorded before fitting). Observed sign is the sign of the estimate.", "")
writeLines(md, here("documentation", "model_results.md"))

message(sprintf("07_models.R done: n used = %d, left out = %d", n_used, n_all - n_used))
