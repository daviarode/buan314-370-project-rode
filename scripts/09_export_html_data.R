# 09_export_html_data.R
# Purpose: write the data, and the student's words, into the interactive report docs/index.html (course Part 11).
#          The page's HTML, CSS and JavaScript are hand-written; this script only fills its marked blocks.
# Inputs : data/processed/nhanes_diabetes_adults.rds, output/tables/*.csv, documentation/{figure_titles.csv,proposal.md}, report/draft/report_draft.md
# Outputs: README.md (name and AI-use blocks only), a rounding note in documentation/wrangling_log.md, output/page_data.json, docs/index.html (marked blocks only), output/tables/explorer_check.csv
# Note   : no person identifiers are exported. Dense scatter plots use rounded positions with counts, so nobody is dropped.
suppressPackageStartupMessages({ library(here); library(dplyr); library(readr); library(jsonlite) })
source(here("scripts", "00_draft.R")); source(here("scripts", "00_style.R"))
tab <- function(f) read_csv(here("output", "tables", f), show_col_types = FALSE)
d <- readRDS(here("data", "processed", "nhanes_diabetes_adults.rds")) |>
  mutate(income = factor(income_band, levels = lev_income), race = factor(race_ethnicity, levels = lev_race),
         age = cut(age_years, c(20, 30, 40, 50, 60, 70, 80, Inf), right = FALSE, labels = lev_age))
ix <- function(f) as.integer(f) - 1L
r2 <- function(x, by) round(round(x / by) * by, 4)

bins <- as.data.frame(table(b = round(d$hba1c_pct * 10)), stringsAsFactors = FALSE)
b <- d |> filter(!is.na(bmi))
pts <- b |> transmute(x = r2(bmi, 0.5), y = round(hba1c_pct, 1), g = diagnosed) |> group_by(x, y, g) |> summarise(n = n(), .groups = "drop")
smooth <- lapply(0:1, function(g) { z <- b[b$diagnosed == g, ]; m <- loess(hba1c_pct ~ bmi, z); x <- seq(min(z$bmi), max(z$bmi), length.out = 80)
  y <- predict(m, data.frame(bmi = x)); k <- x >= 14 & x <= 61; list(x = round(x[k], 2), y = round(y[k], 3)) })
box <- lapply(lev_race, function(r) { v <- d$hba1c_pct[d$race == r]; q <- unname(quantile(v, c(.25, .5, .75))); i <- q[3] - q[1]
  lo <- min(v[v >= q[1] - 1.5 * i]); hi <- max(v[v <= q[3] + 1.5 * i]); o <- as.data.frame(table(v[v < lo | v > hi]), stringsAsFactors = FALSE)
  list(n = length(v), q = q, lo = lo, hi = hi, out = as.numeric(o$Var1), outn = o$Freq) })
mm <- b |> mutate(income = relevel(factor(income_band), ref = "3.5 and above"), race = relevel(factor(race_ethnicity), ref = "Non-Hispanic White"))
m1 <- lm(hba1c_pct ~ age_years + bmi + income + race, mm); m2 <- lm(diagnosed ~ age_years + bmi + income + race, mm)
e1 <- tab("model1_estimates.csv"); e2 <- tab("model2_estimates.csv"); fit <- tab("model_fit.csv")
stopifnot(max(abs(unname(coef(m1)) - e1$estimate)) < 1e-9, max(abs(unname(coef(m2)) - e2$estimate)) < 1e-9)   # same models as 07_models.R
pr <- tibble(p = r2(fitted(m1), 0.05), a = mm$hba1c_pct, e = round(resid(m1), 1))
h2 <- tibble(b = floor(fitted(m2) / 0.05 + 1e-9), g = mm$diagnosed) |> count(g, b) |> group_by(g) |> mutate(s = n / sum(n)) |> ungroup()
cube <- d |> group_by(race, age, income) |> summarise(n = n(), dx = sum(diagnosed), hi = sum(hba1c_pct >= 6.5), .groups = "drop")
R <- tab("eda14_correlation_matrix.csv"); N <- tab("eda14_pairwise_n_matrix.csv")
t10 <- tab("eda10_controlled_by_group.csv") |> filter(by_variable %in% c("income_band", "insured"), level %in% c(lev_income, "Yes", "No"))
ti <- read_csv(here("documentation", "figure_titles.csv"), show_col_types = FALSE); W <- tab("edaW_weighted_vs_unweighted.csv"); sc <- tab("model_scenarios.csv")
g3 <- tab("eda03_diagnosed_by_income.csv"); g5 <- tab("eda05_diagnosed_income_by_race.csv"); g6 <- tab("eda06_diagnosed_age_by_income.csv")
stopifnot(sum(cube$n) == nrow(d), sum(pts$n) == nrow(b), sum(cube$dx) == sum(d$diagnosed))
t9 <- tab("eda09_treatment_by_income_insurance.csv") |> filter(outcome == "any_medication", level %in% c(lev_income, "Yes", "No"))
t11 <- tab("eda11_diagnosed_by_access.csv") |> filter(level %in% c("Yes", "No"))
t12 <- tab("eda12_possible_undiagnosed.csv") |> filter(by_variable %in% c("overall", "income_band"))
D <- list(
  treat = list(l = ifelse(t9$level == "Yes", "Insured", ifelse(t9$level == "No", "Not insured", paste("Income", tolower(t9$level)))), d = t9$n_treated, n = t9$n_denominator),
  access = list(l = paste0(ifelse(t11$by_variable == "insured", "Health insurance: ", "Usual place of care: "), tolower(t11$level)), d = t11$n_diagnosed, n = t11$n_denominator),
  undiag = list(l = ifelse(t12$level == "All", "All adults", t12$level), d = t12$n_possible_undiagnosed, n = t12$n_not_diagnosed),
  lev = list(income = lev_income, race = lev_race, age = lev_age), col = list(income = unname(col_income), race = unname(col_race), diag = unname(col_diagnosed), neutral = col_neutral),
  titles = setNames(lapply(seq_len(nrow(ti)), function(i) c(ti$title[i], ti$subtitle[i])), ti$figure),
  v = list(nall = nrow(d), nraw = 11933L, nmodel = nrow(b), ndiag = sum(d$diagnosed), pdiag = round(100 * mean(d$diagnosed), 1), pw = W$pct_weighted[1], r1 = round(fit$r_squared[1], 3), r2 = round(fit$r_squared[2], 3),
           rmse = round(fit$rmse_hba1c_pct_points[1], 2), below = fit$n_pred_below_0[2], pbelow = round(100 * fit$share_pred_below_0[2], 1), acc = round(100 * mean((fitted(m2) >= .5) == mm$diagnosed), 1), maj = round(100 * mean(mm$diagnosed == 0), 1)),
  hist = list(b = as.integer(bins$b), n = bins$Freq), inc = list(d = g3$n_diagnosed, n = g3$n_denominator),
  race = list(r = match(g5$race_ethnicity, lev_race) - 1, i = match(g5$income_band, lev_income) - 1, d = g5$n_diagnosed, n = g5$n_denominator),
  age = list(a = match(g6$age_group, lev_age) - 1, i = match(g6$income_band, lev_income) - 1, d = g6$n_diagnosed, n = g6$n_denominator),
  pts = list(x = pts$x, y = pts$y, g = pts$g, n = pts$n), smooth = smooth, box = box,
  ctl = list(v = t10$by_variable, l = t10$level, d = t10$n_controlled, n = t10$n_denominator),
  cor = list(v = R[[1]], r = unname(as.matrix(R[, -1])), n = unname(as.matrix(N[, -1]))),
  pva = with(count(pr, p, a), list(x = p, y = a, n = n)), res = with(count(pr, p, e), list(x = p, y = e, n = n)), prob = list(g = h2$g, b = h2$b, s = round(h2$s, 5), n = h2$n),
  est = list(e1 = round(e1$estimate, 3), l1 = round(e1$ci_low, 3), h1 = round(e1$ci_high, 3), e2 = round(100 * e2$estimate, 2), l2 = round(100 * e2$ci_low, 2), h2 = round(100 * e2$ci_high, 2)),
  scen = list(age = sc$age_years, bmi = sc$bmi, inc = sc$income_band, race = sc$race_ethnicity, a = round(sc$pred_hba1c_pct, 2), p = round(100 * sc$pred_probability, 1)),
  cube = list(r = ix(cube$race), a = ix(cube$age), i = ix(cube$income), n = cube$n, dx = cube$dx, hi = cube$hi))
raw_n <- readLines(here("documentation", "wrangling_log.md"), encoding = "UTF-8"); raw_n <- raw_n[grepl("^\\| 1 \\|", raw_n)]
stopifnot(grepl(format(D$v$nraw, big.mark = ","), raw_n))
js <- as.character(toJSON(D, auto_unbox = TRUE, digits = 6)); writeLines(js, here("output", "page_data.json"), useBytes = TRUE)

# ---------- three explorer settings worked out here, to check the page against ----------
chk <- function(r, from, to, what, lab) { z <- d |> filter(r == "All groups" | race == r, as.integer(age) >= from, as.integer(age) <= to)
  y <- if (what == "dx") z$diagnosed == 1 else z$hba1c_pct >= 6.5
  bind_rows(tibble(income = "All", n = nrow(z), yes = sum(y)), z |> mutate(y = y) |> group_by(income) |> summarise(n = n(), yes = sum(y), .groups = "drop") |> mutate(income = as.character(income))) |>
    mutate(group = r, ages = paste(lev_age[from], "to", lev_age[to]), outcome = lab, pct = round(100 * yes / n, 1), .before = 1) }
write_csv(bind_rows(chk("All groups", 1, 7, "dx", "Ever diagnosed"), chk("Non-Hispanic Black", 4, 5, "dx", "Ever diagnosed"), chk("Mexican American", 3, 7, "hi", "HbA1c 6.5% or higher")), here("output", "tables", "explorer_check.csv"))

# ---------- fill the marked blocks in the page ----------
pg <- paste(readLines(here("docs", "index.html"), encoding = "UTF-8", warn = FALSE), collapse = "\n"); Encoding(pg) <- "UTF-8"
fill <- function(pg, tag, new) { a <- sprintf("<!--%s-->", tag); z <- sprintf("<!--/%s-->", tag); i <- regexpr(a, pg, fixed = TRUE); j <- regexpr(z, pg, fixed = TRUE)
  if (i < 0 || j < 0) stop("docs/index.html has no block ", tag); paste0(substr(pg, 1, i - 1), a, "\n", new, "\n", substr(pg, j, nchar(pg))) }
txt <- student_text(); for (k in setdiff(names(txt), c("title", "refs"))) if (grepl(sprintf("<!--TEXT %s-->", k), pg, fixed = TRUE))
  pg <- fill(pg, paste("TEXT", k), if (length(txt[[k]])) md_to_html(txt[[k]]) else "<p class=\"todo\">Student text to come.</p>")
tl <- txt[["title"]]; tl <- trimws(gsub("^[-*] |\\*\\*", "", tl[nzchar(trimws(tl))]))
pg <- fill(pg, "TEXT title", sprintf("<h1>%s</h1>\n<p class=\"by\">%s</p>", if (length(tl) >= 1) html_escape(tl[1]) else "Diabetes, income and race: NHANES 2021 to 2023", if (length(tl) >= 2) paste0(html_escape(tl[2]), " &middot; BUAN 314, University of San Diego, Fall 2026") else "BUAN 314, University of San Diego, Fall 2026"))
for (s in c("Descriptive", "Predictive", "Prescriptive")) pg <- fill(pg, paste("STATEMENT", tolower(s)), html_escape(proposal_statement(s)))
pg <- fill(pg, "DATA", paste0("<script type=\"application/json\" id=\"page-data\">", gsub("</", "<\\/", js, fixed = TRUE), "</script>"))
writeLines(enc2utf8(pg), here("docs", "index.html"), useBytes = TRUE)

# ---------- README: the author's name and AI-use statement, copied from the draft once they are written ----------
rd <- paste(readLines(here("README.md"), encoding = "UTF-8"), collapse = "\n")
if (length(tl) >= 2) rd <- fill(rd, "AUTHOR", paste("Author:", tl[2]))
if (length(txt[["appc"]])) rd <- fill(rd, "AI-USE", paste(txt[["appc"]], collapse = "\n"))
writeLines(enc2utf8(rd), here("README.md"), useBytes = TRUE)
# ---------- wrangling log: 03_clean.R rewrites the log on each run, so the note on rounding is added back here ----------
lg <- readLines(here("documentation", "wrangling_log.md"), encoding = "UTF-8"); lg <- lg[!grepl("^Web page data \\(09_export", lg)]
while (length(lg) && !nzchar(lg[length(lg)])) lg <- lg[-length(lg)]
writeLines(enc2utf8(c(lg, "", sprintf("Web page data (09_export_html_data.R): no rows dropped and the processed file is unchanged. For three scatter plots on the page only, BMI is rounded to 0.5, predicted HbA1c to 0.05 and errors to 0.1, and people with the same values share a dot with a count (%s adults in %s, %s and %s dots).",
  format(nrow(b), big.mark = ","), format(nrow(pts), big.mark = ","), format(length(D$pva$x), big.mark = ","), format(length(D$res$x), big.mark = ",")))), here("documentation", "wrangling_log.md"), useBytes = TRUE)
message(sprintf("09_export_html_data.R: page data %.0f KB; records: BMI scatter %d, predicted/actual %d, errors %d, explorer %d.", nchar(js) / 1024, nrow(pts), length(D$pva$x), length(D$res$x), nrow(cube)))
