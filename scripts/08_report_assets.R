# 08_report_assets.R
# Purpose: write everything in the LaTeX report that comes from data, so no number is typed by hand (course Part 10).
# Inputs : output/tables/*.csv, data/processed/nhanes_diabetes_adults.rds, documentation/{codebook,wrangling_log,proposal}.md,
#          report/draft/report_draft.md (the student's words, copied unchanged), output/figures/*.pdf
# Outputs: report/static/numbers.tex, report/static/tables/*.tex, report/static/text/*.tex, report/static/figures/*.pdf
suppressPackageStartupMessages({ library(here); library(dplyr); library(readr) })
source(here("scripts", "00_draft.R"))
st <- function(...) here("report", "static", ...)
for (x in c("tables", "text", "figures")) dir.create(st(x), recursive = TRUE, showWarnings = FALSE)
tab <- function(f) read_csv(here("output", "tables", f), show_col_types = FALSE)
n0 <- function(x) format(round(x), big.mark = ",", trim = TRUE); p1 <- function(x) sprintf("%.1f\\%%", x)
minus <- function(x) sub("^-", "$-$", x); f <- function(x, k) minus(sprintf(paste0("%.", k, "f"), x))
put <- function(x, ...) writeLines(enc2utf8(x), st(...), useBytes = TRUE)
d <- readRDS(here("data", "processed", "nhanes_diabetes_adults.rds"))
band_lab <- function(x) ifelse(x == "Not reported", x, paste0(x))

# ---------- student text ----------
txt <- student_text()
blank_box <- function(k) sprintf("\\blankslot{%s}", k)
where <- c(exec = "Executive summary", "1" = "Section 1", "2" = "Section 2", "3" = "Section 3", "4.1" = "4.1", "4.2" = "4.2", "4.3" = "4.3", "4.4" = "4.4",
           "4.5" = "4.5", "4.6" = "4.6", "4.7" = "4.7", "4.8" = "4.8", "4.9" = "4.9", "5.1" = "5.1", "5.2" = "5.2", "5.3" = "5.3",
           "6" = "Section 6", "7" = "Section 7", "8" = "Section 8", appc = "Appendix C")
fname <- function(k) paste0("s", gsub(".", "-", k, fixed = TRUE), ".tex")
for (k in names(where)) put(if (length(txt[[k]])) md_to_tex(txt[[k]]) else blank_box(where[[k]]), "text", fname(k))
tl <- txt[["title"]]; tl <- trimws(gsub("^[-*] |\\*\\*", "", tl[nzchar(trimws(tl))]))
put(c(sprintf("\\newcommand{\\reporttitle}{%s}", if (length(tl) >= 1) tex_escape(tl[1]) else "\\blankslot{Report title}"),
      sprintf("\\newcommand{\\reportauthor}{%s}", if (length(tl) >= 2) tex_escape(tl[2]) else "\\blankslot{Your name}"),
      sprintf("\\newcommand{\\reportdate}{%s}", if (length(tl) >= 3) tex_escape(tl[3]) else "\\blankslot{Date}")), "text", "title.tex")
for (s in c("Descriptive", "Predictive", "Prescriptive")) put(tex_escape(proposal_statement(s)), "text", paste0("statement_", tolower(s), ".tex"))
put(if (length(txt[["refs"]])) md_to_tex(txt[["refs"]]) else "% no extra references added by the student", "text", "refs_extra.tex")

# ---------- numbers.tex ----------
fit <- tab("model_fit.csv"); cl <- tab("model2_classification.csv"); w <- tab("edaW_weighted_vs_unweighted.csv")
v <- function(m) cl$value[cl$measure == m]; e1 <- tab("model1_estimates.csv"); e2 <- tab("model2_estimates.csv")
wl <- readLines(here("documentation", "wrangling_log.md"), encoding = "UTF-8"); wl <- wl[grepl("^\\| [0-9]+ \\|", wl)]
wr <- do.call(rbind, lapply(strsplit(sub("^\\|\\s*", "", wl), "\\s*\\|\\s*"), function(x) x[1:6]))
num <- function(x) as.numeric(gsub(",", "", x)); rows_in <- num(wr[1, 4]); rows_adult <- num(wr[2, 5]); rows_end <- num(wr[nrow(wr), 5])
stopifnot(rows_end == nrow(d))
mac <- c(NRaw = n0(rows_in), NAdult = n0(rows_adult), NAll = n0(nrow(d)), NCols = ncol(d), NModel = n0(fit$n_used[1]), NNoBmi = n0(fit$rows_left_out[1]),
  NDiag = n0(sum(d$diagnosed)), PctDiag = p1(100 * mean(d$diagnosed)), PctDiagWeighted = p1(w$pct_weighted[w$by_variable == "overall"]),
  RsqOne = sprintf("%.3f", fit$r_squared[1]), RsqTwo = sprintf("%.3f", fit$r_squared[2]), AdjRsqOne = sprintf("%.3f", fit$adj_r_squared[1]), AdjRsqTwo = sprintf("%.3f", fit$adj_r_squared[2]),
  Rmse = sprintf("%.2f", fit$rmse_hba1c_pct_points[1]), NBelowZero = n0(fit$n_pred_below_0[2]), PctBelowZero = p1(100 * fit$share_pred_below_0[2]), NAboveOne = n0(fit$n_pred_above_1[2]),
  MinProb = f(fit$min_pred[2], 2), MaxProb = f(fit$max_pred[2], 2), PctCorrect = p1(100 * v("share classified correctly (cutoff 0.5)")),
  PctMajority = p1(100 * v("share correct always guessing majority category (no)")))
put(c("% Written by scripts/08_report_assets.R. Do not edit by hand.", sprintf("\\newcommand{\\%s}{%s}", names(mac), mac)), "numbers.tex")

# ---------- table helper ----------
wtab <- function(file, caption, label, align, head, rows, note = NULL, size = "\\small") {
  put(c("\\begin{table}[htbp]", "\\centering", size, sprintf("\\caption{%s}\\label{tab:%s}", caption, label), sprintf("\\begin{tabular}{%s}", align), "\\toprule",
        paste(paste(head, collapse = " & "), "\\\\"), "\\midrule", paste(apply(as.matrix(rows), 1, paste, collapse = " & "), "\\\\"), "\\bottomrule", "\\end{tabular}",
        if (!is.null(note)) sprintf("\\par\\vspace{3pt}{\\footnotesize %s\\par}", note), "\\end{table}"), "tables", file)
}
# key variables
cb <- readLines(here("documentation", "codebook.md"), encoding = "UTF-8"); cb <- cb[grepl("^\\| [a-z_0-9]+ \\|", cb) & !grepl("^\\| Name", cb)]
cbm <- do.call(rbind, lapply(strsplit(gsub("**", "^", sub("^\\|\\s*", "", cb), fixed = TRUE), "\\s*\\|\\s*"), function(x) x[1:9])); stopifnot(nrow(cbm) == ncol(d))
kv <- tribble(~name, ~lab, ~vals,
  "age_years", "Age", "20 to 80 years (80 means 80 or older)", "race_ethnicity", "Race/ethnicity", "6 groups", "income_band", "Income-to-poverty band", "Below 1.3; 1.3 to under 3.5; 3.5 and above; Not reported",
  "bmi", "Body mass index", paste(range(d$bmi, na.rm = TRUE), collapse = " to "), "insured", "Has health insurance", "Yes, No", "usual_place_of_care", "Has a usual place of care", "Yes, No",
  "diagnosed", "Ever told by a doctor they have diabetes", "Yes, No", "hba1c_pct", "HbA1c (\\%)", paste(range(d$hba1c_pct), collapse = " to "),
  "any_medication", "Takes insulin or diabetes pills", "Yes, No (diagnosed adults only)", "hba1c_controlled", "HbA1c under 7\\%", "Yes, No (diagnosed adults only)")
kv$miss <- vapply(kv$name, function(z) { x <- if (z %in% c("any_medication", "hba1c_controlled")) d[[z]][d$diagnosed == 1] else d[[z]]; n0(sum(is.na(x))) }, "")
wtab("key_variables.tex", "Key variables", "vars", "lp{8.2cm}r", c("Variable", "Values", "Missing"), kv[, c("lab", "vals", "miss")],
     sprintf("n = %s adults. For the last two variables, missing is counted among the %s diagnosed adults. Appendix A has all %d variables.", mac["NAll"], mac["NDiag"], ncol(d)))
# cleaning decisions
usual34 <- sub(".*\\(([0-9]+) values of code 3.*", "\\1", wl[8])
wtab("cleaning.tex", "Cleaning decisions and their effect on the number of people", "clean", "p{10.2cm}rr", c("Decision", "Before", "After"), rbind(
  c("Kept adults aged 20 and older", n0(rows_in), n0(rows_adult)), c("Kept people with an HbA1c result", n0(rows_adult), n0(rows_end)),
  c(sprintf("Counted ``borderline'' (%s people) as not diagnosed", n0(sum(d$borderline))), n0(rows_end), n0(rows_end)),
  c(sprintf("Kept people with no reported income (%s) as their own group", n0(sum(is.na(d$income_poverty_ratio)))), n0(rows_end), n0(rows_end)),
  c(sprintf("Counted more than one usual place of care (%s people) as yes", usual34), n0(rows_end), n0(rows_end)),
  c(sprintf("Marked refused or don't know on insurance (%s people) as missing", n0(sum(is.na(d$insured)))), n0(rows_end), n0(rows_end)),
  c(sprintf("Kept people with no BMI (%s); both models leave them out", n0(sum(is.na(d$bmi)))), n0(rows_end), n0(rows_end))), "Appendix B lists every step.")
# exploration tables
t4 <- tab("eda04_diagnosed_by_race.csv")
wtab("diag_race.tex", "Share ever diagnosed, by race/ethnicity", "race", "lrrr", c("Race/ethnicity", "Diagnosed", "n", "Share"), data.frame(tex_escape(t4$level), n0(t4$n_diagnosed), n0(t4$n_denominator), p1(t4$pct_diagnosed)))
t9 <- tab("eda09_treatment_by_income_insurance.csv") |> filter(outcome == "any_medication", level %in% c("Below 1.3", "1.3 to under 3.5", "3.5 and above", "Not reported", "Yes", "No"))
wtab("treatment.tex", "Diagnosed adults taking insulin or diabetes pills", "treat", "lrrr", c("Group", "Treated", "n", "Share"),
     data.frame(ifelse(t9$level == "Yes", "Insured", ifelse(t9$level == "No", "Not insured", paste("Income", tolower(t9$level)))), n0(t9$n_treated), n0(t9$n_denominator), p1(100 * t9$share_treated)), "n counts diagnosed adults with a known answer.")
t11 <- tab("eda11_diagnosed_by_access.csv") |> filter(level %in% c("Yes", "No"))
wtab("access.tex", "Share ever diagnosed, by access to care", "access", "lrrr", c("Group", "Diagnosed", "n", "Share"),
     data.frame(paste0(ifelse(t11$by_variable == "insured", "Health insurance: ", "Usual place of care: "), tolower(t11$level)), n0(t11$n_diagnosed), n0(t11$n_denominator), p1(t11$pct_diagnosed)))
t12 <- tab("eda12_possible_undiagnosed.csv") |> filter(by_variable %in% c("overall", "income_band"))
wtab("undiagnosed.tex", "Adults never told they have diabetes whose HbA1c is 6.5\\% or higher", "undiag", "lrrr", c("Income-to-poverty band", "HbA1c 6.5\\% or higher", "Not diagnosed", "Share"),
     data.frame(ifelse(t12$level == "All", "All adults", t12$level), n0(t12$n_possible_undiagnosed), n0(t12$n_not_diagnosed), p1(100 * t12$share_of_not_diagnosed)))
# model tables and equations
short <- c("Intercept", "Age (per year)", "BMI (per kg/m$^2$)", "Income below 1.3", "Income 1.3 to under 3.5", "Income not reported", "Mexican American", "Other Hispanic", "Non-Hispanic Black", "Non-Hispanic Asian", "Other or multi-racial")
stopifnot(nrow(e1) == 11, grepl("Below 1.3", e1$term[4]), grepl("Mexican", e1$term[7]), grepl("Black", e1$term[9]), grepl("Asian", e1$term[10]), identical(e1$term, e2$term))
base_note <- "Income is compared with the highest band (3.5 and above); race/ethnicity with Non-Hispanic White. Intervals do not account for the survey design."
wtab("slopes.tex", "Slopes for both models", "slopes", "lrrrr", c("", "\\multicolumn{2}{c}{Model 1: HbA1c (points)}", "\\multicolumn{2}{c}{Model 2: probability (points)} \\\\ Predictor & Estimate & 95\\% interval & Estimate & 95\\% interval"),
     data.frame(short, f(e1$estimate, 3), paste(f(e1$ci_low, 3), "to", f(e1$ci_high, 3)), f(100 * e2$estimate, 2), paste(f(100 * e2$ci_low, 2), "to", f(100 * e2$ci_high, 2))),
     paste0("n = ", mac["NModel"], ". ", base_note, " Model 1 is in percentage points of HbA1c; Model 2 is in percentage points of the probability of being diagnosed."))
eqn <- function(e, lhs, k) { nm <- c("", "\\text{Age}", "\\text{BMI}", paste0("\\text{", c("Income below 1.3", "Income 1.3 to 3.5", "Income not reported", "Mexican American", "Other Hispanic", "NH Black", "NH Asian", "Other/multi-racial"), "}"))
  tm <- sprintf(paste0("%s%.", k, "f%s"), ifelse(e$estimate < 0, "-", "+"), abs(e$estimate), ifelse(nm == "", "", paste0("\\,", nm))); tm[1] <- sub("^\\+", "", tm[1])
  g <- split(tm, c(1, 1, 1, 2, 2, 2, 3, 3, 4, 4, 4)); c("\\begin{align*}", paste0(lhs, " ={}& ", paste(vapply(g, paste, "", collapse = " "), collapse = " \\\\\n & ")), "\\end{align*}") }
put(eqn(e1, "\\widehat{\\text{HbA1c}}", 3), "tables", "equation1.tex"); put(eqn(e2, "\\widehat{P(\\text{diagnosed})}", 3), "tables", "equation2.tex")
wtab("classification.tex", "Model 2: predicted against actual, calling 0.5 or more a yes", "class", "lrr", c("", "Predicted no", "Predicted yes"),
     rbind(c("Actually not diagnosed", n0(v("actual no, predicted no")), n0(v("actual no, predicted yes"))), c("Actually diagnosed", n0(v("actual yes, predicted no")), n0(v("actual yes, predicted yes")))),
     sprintf("Classified correctly: %s. Always guessing ``no'' would be correct for %s.", mac["PctCorrect"], mac["PctMajority"]))
sc <- tab("model_scenarios.csv")
wtab("scenarios.tex", "Predictions for three example people", "scen", "rrrllrr", c("Case", "Age", "BMI", "Income band", "Race/ethnicity", "HbA1c", "Probability"),
     data.frame(sc$case, sc$age_years, sc$bmi, sc$income_band, sc$race_ethnicity, paste0(f(sc$pred_hba1c_pct, 2), "\\%"), p1(100 * sc$pred_probability)),
     if (all(grepl("^none", sc$extrapolation_flag))) "All values lie inside the range of the data." else "Some values lie outside the range of the data.")
# appendices
brk <- function(x) gsub("\\_", "\\_\\allowbreak ", tex_escape(x), fixed = TRUE)
ltab <- function(file, cap, lab, align, head, m) put(c("{\\scriptsize\\setlength{\\tabcolsep}{4pt}", sprintf("\\begin{longtable}{%s}", align), sprintf("\\caption{%s}\\label{tab:%s}\\\\", cap, lab), "\\toprule", paste(paste(head, collapse = " & "), "\\\\"), "\\midrule\\endfirsthead",
  "\\toprule", paste(paste(head, collapse = " & "), "\\\\"), "\\midrule\\endhead", "\\bottomrule\\endfoot", paste(apply(m, 1, paste, collapse = " & "), "\\\\[2pt]"), "\\end{longtable}}"), "tables", file)
L <- function(cm) sprintf(">{\\raggedright\\arraybackslash}p{%scm}", cm)
cbx <- cbm[, c(1, 2, 4, 5, 6, 7, 8)]; cbx[] <- brk(cbx)
ltab("codebook.tex", "Codebook: all variables in the processed data", "codebook", paste0(L(2.0), L(2.2), L(1.5), L(3.3), L(1.3), L(1.6), L(2.3)), c("Name", "Label", "Units", "Allowed values", "Missing", "From", "Transformation"), cbx)
wx <- wr[, 1:5]; wx[, 3] <- sub("^\\(a\\):?\\s*", "", wx[, 3]); wx[wx[, 3] == "", 3] <- "approved as proposed"; wx[] <- brk(gsub("**", "", wx, fixed = TRUE))
ltab("wrangling.tex", "Wrangling log: every cleaning step", "wrangling", paste0("r", L(5.8), L(3.6), "rr"), c("Step", "What changed", "Why", "Before", "After"), wx)
# figures
figs <- c("fig01_hba1c_hist", "fig03_diag_by_income", "fig05_diag_income_by_race", "fig06_diag_age_by_income", "fig07_hba1c_vs_bmi", "fig08_hba1c_by_race", "fig10_control_by_group",
          "fig_corr_heatmap", "fig_m1_pred_vs_actual", "fig_m1_resid_vs_pred", "fig_m2_pred_prob_by_actual")
stopifnot(all(file.copy(here("output", "figures", paste0(figs, ".pdf")), st("figures"), overwrite = TRUE)))
left <- names(where)[!vapply(names(where), function(k) length(txt[[k]]) > 0, TRUE)]
words <- length(unlist(strsplit(paste(txt[["exec"]], collapse = " "), "\\s+"))) * (length(txt[["exec"]]) > 0)
message(sprintf("08_report_assets.R: %d of %d writing slots filled%s. Executive summary: %d words (limit 250).", length(where) + 1 - length(left) - (length(tl) < 3), length(where) + 1,
                if (length(left)) paste0("; still blank: ", paste(c(if (length(tl) < 3) "title page", left), collapse = ", ")) else "", words))
