# 06_figures.R -- Part 7 figures: seven figures tied to the EDA sub-questions in documentation/eda_plan.md
#                 (the eighth, the correlation heat map, is made by 05_eda_tables.R).
# Purpose : draw each figure from the processed data, print the table behind it and its variable-to-aesthetic mapping,
#           and save PNG (300 dpi) and PDF, 6.5 in wide, in output/figures/.
# Inputs  : data/processed/nhanes_diabetes_adults.rds (5,767 rows); scripts/00_style.R (theme, colors, save_fig);
#           documentation/figure_titles.csv (figure, title, subtitle, status) -- the TITLES come from this file.
# Outputs : output/figures/fig01_hba1c_hist, fig03_diag_by_income, fig05_diag_income_by_race, fig06_diag_age_by_income,
#           fig07_hba1c_vs_bmi, fig08_hba1c_by_race, fig10_control_by_group (.png and .pdf);
#           documentation/figure_titles.csv ONLY if it does not exist yet (draft titles built from the computed numbers).
# Titles  : the course wants titles that state the finding in the student's own words. Until then the CSV holds a factual
#           assistant draft (status column). Edit title/subtitle in the CSV and rerun this script; the figures pick it up.
#           The script never overwrites an existing CSV.
# Notes   : no data are dropped from any statistic. Where an axis range is limited, coord_cartesian() is used (points outside are
#           still in the boxplot/smoother calculations) and the caption states how many fall outside.
suppressMessages({library(here); library(tidyverse)})
source(here("scripts", "00_style.R"))

d <- readRDS(here("data", "processed", "nhanes_diabetes_adults.rds"))
stopifnot(nrow(d) == 5767, setequal(levels(d$income_band), lev_income), setequal(levels(d$race_ethnicity), lev_race))
d <- d %>% mutate(
  income_band    = factor(income_band, levels = lev_income),
  race_ethnicity = factor(race_ethnicity, levels = lev_race),
  age_group = cut(age_years, c(20, 30, 40, 50, 60, 70, 80, Inf), right = FALSE, labels = lev_age),   # same bins as 05_eda_tables.R
  diag_f = factor(ifelse(diagnosed == 1, "Yes", "No"), levels = lev_diag))

# ---------- helpers ----------
fmt_n <- function(x) format(x, big.mark = ",", trim = TRUE)
pct1  <- function(x) sprintf("%.1f%%", x)
src   <- "Source: CDC NHANES, August 2021 to August 2023; adults 20 and older with an HbA1c result."
cap   <- function(shown, extra = NULL) paste(str_wrap(c(paste0(src, " ", shown), extra), width = 100), collapse = "\n")   # wrap so it fits 6.5 in
prop_tab <- function(df, ...) df %>% group_by(...) %>%
  summarise(n = n(), n_yes = sum(flag == 1), pct = 100 * n_yes / n, .groups = "drop")
show_fig <- function(id, question, tbl, x, y, colour = "none", size = "none (fixed)", shape = "none (fixed)", facet = "none") {
  cat("\n", strrep("=", 100), "\n", id, " -- ", question, "\n", sep = "")
  print(as.data.frame(tbl), digits = 4, row.names = FALSE)
  cat("MAPPING  x: ", x, " | y: ", y, " | color: ", colour, " | size: ", size, " | shape: ", shape, " | facet: ", facet, "\n", sep = "")
}

# ---------- numbers behind every figure (also used for the draft titles) ----------
t01 <- tibble(n = nrow(d), median = median(d$hba1c_pct), n_ge_5.7 = sum(d$hba1c_pct >= 5.7), pct_ge_5.7 = 100 * mean(d$hba1c_pct >= 5.7),
              n_ge_6.5 = sum(d$hba1c_pct >= 6.5), pct_ge_6.5 = 100 * mean(d$hba1c_pct >= 6.5),
              n_below_4 = sum(d$hba1c_pct < 4), n_above_12 = sum(d$hba1c_pct > 12))
t03 <- d %>% mutate(flag = diagnosed) %>% prop_tab(income_band)
t05 <- d %>% mutate(flag = diagnosed) %>% prop_tab(race_ethnicity, income_band)
t06 <- d %>% mutate(flag = diagnosed) %>% prop_tab(age_group, income_band)
d07 <- d %>% filter(!is.na(bmi))
t07 <- d07 %>% group_by(diag_f) %>% summarise(n = n(), median_hba1c = median(hba1c_pct), median_bmi = median(bmi), .groups = "drop")
r07 <- cor(d07$bmi, d07$hba1c_pct)
t08 <- d %>% group_by(race_ethnicity) %>% summarise(n = n(), median = median(hba1c_pct), q1 = quantile(hba1c_pct, .25), q3 = quantile(hba1c_pct, .75),
                                                    min = min(hba1c_pct), max = max(hba1c_pct), n_outside_4_10 = sum(hba1c_pct < 4 | hba1c_pct > 10), .groups = "drop")
dd <- d %>% filter(diagnosed == 1)
t10 <- bind_rows(
  dd %>% mutate(flag = hba1c_controlled) %>% prop_tab(level = income_band) %>% mutate(panel = "Income band", level = as.character(level)),
  dd %>% filter(!is.na(insured)) %>% mutate(flag = hba1c_controlled, level = ifelse(insured == "Yes", "Insured", "Not insured")) %>%
    prop_tab(level) %>% mutate(panel = "Insurance")) %>%
  select(panel, level, n, n_yes, pct)

# ---------- draft titles: factual, numbers only, written once if the CSV is absent ----------
titles_file <- here("documentation", "figure_titles.csv")
if (!file.exists(titles_file)) {
  hi <- function(t, v) t[[v]][which.max(t$pct)]; lo <- function(t, v) t[[v]][which.min(t$pct)]
  gap05 <- t05 %>% filter(income_band %in% c("Below 1.3", "3.5 and above")) %>%
    select(race_ethnicity, income_band, pct) %>% pivot_wider(names_from = income_band, values_from = pct) %>%
    mutate(gap = `Below 1.3` - `3.5 and above`)
  a06 <- t06 %>% filter(age_group == "20-29"); b06 <- t06 %>% filter(age_group == "80+")
  m08 <- t08 %>% arrange(median)
  t10i <- t10 %>% filter(panel == "Income band"); t10s <- t10 %>% filter(panel == "Insurance")
  draft <- tribble(
    ~figure, ~title, ~subtitle,
    "fig01_hba1c_hist", paste0(pct1(t01$pct_ge_6.5), " of adults have HbA1c at or above 6.5%, and ", pct1(t01$pct_ge_5.7), " are at or above 5.7%"),
      paste0("HbA1c (glycohemoglobin) for ", fmt_n(t01$n), " adults; median ", t01$median, "%"),
    "fig03_diag_by_income", paste0("Diagnosed share is ", pct1(t03$pct[1]), " in the lowest income band vs ", pct1(t03$pct[3]), " in the highest"),
      "Share of adults ever told by a doctor they have diabetes, by income-to-poverty band",
    "fig05_diag_income_by_race", paste0("The lowest-minus-highest income-band gap in diagnosed share runs from ", sprintf("%.1f", min(gap05$gap)), " points (",
      gap05$race_ethnicity[which.min(gap05$gap)], ") to ", sprintf("%.1f", max(gap05$gap)), " points (", gap05$race_ethnicity[which.max(gap05$gap)], ")"),
      "Share of adults ever told by a doctor they have diabetes, by income band within race/ethnicity group",
    "fig06_diag_age_by_income", paste0("Diagnosed share is ", sprintf("%.1f", min(a06$pct)), " to ", pct1(max(a06$pct)), " across income bands at ages 20-29, and ",
      sprintf("%.1f", min(b06$pct)), " to ", pct1(max(b06$pct)), " at ages 80 and older"),
      "Share of adults ever told by a doctor they have diabetes, by age group and income band",
    "fig07_hba1c_vs_bmi", paste0("HbA1c and BMI have a correlation of r = ", sprintf("%.2f", r07), " (n = ", fmt_n(nrow(d07)), "); median HbA1c is ",
      sprintf("%.1f", t07$median_hba1c[t07$diag_f == "Yes"]), "% in diagnosed adults vs ", sprintf("%.1f", t07$median_hba1c[t07$diag_f == "No"]), "% in adults not diagnosed"),
      "Each point is one adult; lines are loess smoothers fitted separately for diagnosed and not diagnosed",
    "fig08_hba1c_by_race", paste0("Median HbA1c ranges from ", m08$median[1], "% (", m08$race_ethnicity[1], ") to ", m08$median[nrow(m08)], "% (",
      m08$race_ethnicity[nrow(m08)], ") across race/ethnicity groups"),
      "Boxes show the middle 50% of HbA1c values in each group; the line is the median",
    "fig10_control_by_group", paste0("Among diagnosed adults, ", pct1(t10i$pct[1]), " in the lowest income band have HbA1c under 7% vs ", pct1(t10i$pct[3]),
      " in the highest"),
      paste0("Share with HbA1c below 7%, among adults ever told by a doctor they have diabetes. By insurance: ", pct1(t10s$pct[t10s$level == "Insured"]),
             " of insured adults (n = ", t10s$n[t10s$level == "Insured"], ") vs ", pct1(t10s$pct[t10s$level == "Not insured"]), " of uninsured adults (n = ", t10s$n[t10s$level == "Not insured"], ")"))
  draft$status <- "assistant draft — student to approve or rewrite"
  write_csv(draft, titles_file)
  message("Wrote draft titles to documentation/figure_titles.csv")
}
titles <- read_csv(titles_file, show_col_types = FALSE)
ttl <- function(id, width = 68) {
  r <- titles %>% filter(figure == id)
  if (nrow(r) != 1) stop("documentation/figure_titles.csv needs exactly one row for ", id)
  sub <- if (is.na(r$subtitle) || r$subtitle == "") NULL else str_wrap(r$subtitle, width + 22)
  list(title = str_wrap(r$title, width), subtitle = sub)
}
L <- function(id, ..., caption) { t <- ttl(id); labs(title = t$title, subtitle = t$subtitle, ..., caption = caption) }

# =====================================================================================================================
# fig01: sub-question 1 -- HbA1c distribution with the 5.7 and 6.5 thresholds
# =====================================================================================================================
show_fig("fig01_hba1c_hist", "SQ1: How is HbA1c distributed, and how many adults are at or above 5.7% and 6.5%?", t01,
         x = "hba1c_pct (numeric, %)", y = "count of adults per 0.1-point bin (computed by geom_histogram)")
n_out01 <- t01$n_below_4 + t01$n_above_12
ymax01 <- max(table(cut(d$hba1c_pct, seq(0, 18, 0.1), right = FALSE)))
# closed = "left": a value of exactly 5.7 or 6.5 is drawn to the right of its threshold line, matching "at or above"
p01 <- ggplot(d, aes(hba1c_pct)) +
  geom_histogram(binwidth = 0.1, boundary = 0, closed = "left", fill = col_neutral, colour = "white", linewidth = 0.1) +
  geom_vline(xintercept = c(5.7, 6.5), linetype = "dashed", colour = col_ink, linewidth = 0.6) +
  annotate("text", x = 5.62, y = ymax01 * 0.92, label = "Prediabetes range\nstarts (5.7%)", hjust = 1, vjust = 1, size = 3.7, lineheight = 0.95, colour = col_ink) +
  annotate("text", x = 6.58, y = ymax01 * 0.66, label = "Diabetes\nthreshold (6.5%)", hjust = 0, vjust = 1, size = 3.7, lineheight = 0.95, colour = col_ink) +
  scale_x_continuous(breaks = 4:12) +
  scale_y_continuous(expand = expansion(mult = c(0, 0.05))) +
  coord_cartesian(xlim = c(4, 12)) +
  L("fig01_hba1c_hist", x = "HbA1c, glycohemoglobin (% of hemoglobin)", y = "Number of adults (per 0.1-point bin)",
    caption = cap(paste0("n = ", fmt_n(t01$n), " rows shown in the data."), paste0("The axis is cut at 4% and 12%; ", n_out01, " adults (", t01$n_below_4, " below 4%, ", t01$n_above_12, " above 12%) lie outside the view.", ""))) +
  theme_project()
save_fig(p01, "fig01_hba1c_hist", 4.3)

# =====================================================================================================================
# fig03: sub-question 3 -- % diagnosed by income band
# =====================================================================================================================
show_fig("fig03_diag_by_income", "SQ3: How does the diagnosis rate differ across income-to-poverty bands?", t03,
         x = "income_band (ordered factor)", y = "% diagnosed (computed; numeric)", colour = "income_band (same as x; redundant, legend hidden)")
p03 <- t03 %>% mutate(lab = paste0(sprintf("%.1f", pct), "%\nn = ", fmt_n(n))) %>%
  ggplot(aes(income_band, pct, fill = income_band)) +
  geom_col(width = 0.65) +
  geom_text(aes(label = lab), vjust = -0.3, size = 3.8, lineheight = 0.95, colour = col_ink) +
  scale_fill_manual(values = col_income, guide = "none") +
  scale_y_continuous(limits = c(0, 25), expand = expansion(mult = c(0, 0)), labels = function(x) paste0(x, "%")) +
  L("fig03_diag_by_income", x = "Income-to-poverty ratio band (family income relative to the poverty line)",
    y = "Adults ever told by a doctor\nthey have diabetes (%)",
    caption = cap(paste0("n = ", fmt_n(sum(t03$n)), " rows shown."), "Borderline diabetes is counted as not diagnosed. \"Not reported\" = no income ratio recorded.")) +
  theme_project() + theme(panel.grid.major.x = element_blank())
save_fig(p03, "fig03_diag_by_income", 4.5)

# =====================================================================================================================
# fig05: sub-question 5 -- % diagnosed by income band within race/ethnicity (three variables)
# =====================================================================================================================
show_fig("fig05_diag_income_by_race", "SQ5: Does the income gap in diagnosis hold within each race/ethnicity group?", t05,
         x = "% diagnosed (numeric)", y = "race_ethnicity (factor, fixed order, one row per group) with a small vertical offset per income band",
         colour = "income_band (ordered factor)")
off <- c("Below 1.3" = 0.27, "1.3 to under 3.5" = 0.09, "3.5 and above" = -0.09, "Not reported" = -0.27)
d05 <- t05 %>% mutate(row = length(lev_race) + 1 - as.integer(race_ethnicity), ypos = row + off[as.character(income_band)])
p05 <- ggplot(d05, aes(pct, ypos, colour = income_band)) +
  geom_hline(yintercept = seq(1.5, length(lev_race) - 0.5, 1), colour = "grey80", linewidth = 0.3) +
  geom_point(size = 3.2) +
  scale_colour_manual(values = col_income, name = "Income-to-poverty band") +
  scale_y_continuous(breaks = length(lev_race):1, labels = str_wrap(lev_race, 20), limits = c(0.5, length(lev_race) + 0.5), expand = c(0, 0)) +
  scale_x_continuous(limits = c(0, 30), labels = function(x) paste0(x, "%")) +
  guides(colour = guide_legend(nrow = 2, override.aes = list(size = 3.5))) +
  L("fig05_diag_income_by_race", x = "Adults ever told by a doctor they have diabetes (%)", y = "Race/ethnicity group",
    caption = cap(paste0("n = ", fmt_n(sum(t05$n)), " rows shown in ", nrow(t05), " groups; smallest group n = ", min(t05$n), "."),
                  "Rows hold the four income bands for one group, top to bottom: lowest band to \"Not reported\".")) +
  theme_project() + theme(panel.grid.major.y = element_blank(), legend.title = element_text(size = 10, face = "bold"))
save_fig(p05, "fig05_diag_income_by_race", 5.4)

# =====================================================================================================================
# fig06: sub-question 6 -- % diagnosed by age group, one line per income band (three variables)
# =====================================================================================================================
show_fig("fig06_diag_age_by_income", "SQ6: Is the income pattern just age? Diagnosis by age group within income band", t06,
         x = "age_group (ordered factor, 7 decades)", y = "% diagnosed (numeric)", colour = "income_band (ordered factor; also the line grouping)")
p06 <- ggplot(t06, aes(age_group, pct, colour = income_band, group = income_band)) +
  geom_line(linewidth = 0.9) + geom_point(size = 2.4) +
  scale_colour_manual(values = col_income, name = "Income-to-poverty band") +
  scale_y_continuous(limits = c(0, 40), labels = function(x) paste0(x, "%"), expand = expansion(mult = c(0, 0.02))) +
  guides(colour = guide_legend(nrow = 2)) +
  L("fig06_diag_age_by_income", x = "Age group (years)", y = "Adults ever told by a doctor\nthey have diabetes (%)",
    caption = cap(paste0("n = ", fmt_n(sum(t06$n)), " rows shown in ", nrow(t06), " age-by-income groups; smallest group n = ", min(t06$n), "."),
                  "Age 80 is the top code in NHANES (80 or older).")) +
  theme_project() + theme(legend.title = element_text(size = 10, face = "bold"))
save_fig(p06, "fig06_diag_age_by_income", 4.8)

# =====================================================================================================================
# fig07: sub-question 7 -- HbA1c vs BMI, colored by diagnosis (three variables)
# =====================================================================================================================
x_lim <- c(15, 60); y_lim <- c(4, 14)
n_out07 <- sum(d07$bmi < x_lim[1] | d07$bmi > x_lim[2] | d07$hba1c_pct < y_lim[1] | d07$hba1c_pct > y_lim[2])
show_fig("fig07_hba1c_vs_bmi", "SQ7: How does HbA1c relate to BMI, and does it differ by diagnosis?", t07 %>% mutate(r_hba1c_bmi = r07, n_total = nrow(d07)),
         x = "bmi (numeric, kg/m2)", y = "hba1c_pct (numeric, %)", colour = "diagnosed (binary factor No/Yes)")
d07 <- d07 %>% arrange(diag_f)       # draw "Yes" last so it is not hidden under the many "No" points
p07 <- ggplot(d07, aes(bmi, hba1c_pct, colour = diag_f)) +
  geom_point(alpha = 0.3, size = 1.2, stroke = 0) +
  geom_smooth(aes(group = diag_f), method = "loess", formula = y ~ x, se = FALSE, colour = "white", linewidth = 2.6) +
  geom_smooth(method = "loess", formula = y ~ x, se = FALSE, linewidth = 1.2) +
  scale_colour_manual(values = col_diagnosed, name = "Doctor told you have diabetes") +
  coord_cartesian(xlim = x_lim, ylim = y_lim, expand = FALSE) +
  scale_x_continuous(breaks = seq(15, 60, 5)) + scale_y_continuous(breaks = 4:14) +
  guides(colour = guide_legend(override.aes = list(alpha = 1, size = 3))) +
  L("fig07_hba1c_vs_bmi", x = "Body mass index (kg/m²)", y = "HbA1c (%)",
    caption = cap(paste0("n = ", fmt_n(nrow(d07)), " rows shown (", fmt_n(sum(is.na(d$bmi))), " with no BMI are left out)."),
                  paste0("The view is cut at BMI 15 to 60 and HbA1c 4% to 14%; ", n_out07, " points lie outside but are included in the smoothers."))) +
  theme_project() + theme(legend.title = element_text(size = 10, face = "bold"))
save_fig(p07, "fig07_hba1c_vs_bmi", 4.8)

# =====================================================================================================================
# fig08: sub-question 8 -- HbA1c by race/ethnicity (numeric x categorical)
# =====================================================================================================================
show_fig("fig08_hba1c_by_race", "SQ8: How does HbA1c differ across race/ethnicity groups?", t08,
         x = "hba1c_pct (numeric, %)", y = "race_ethnicity (factor, fixed order)", colour = "none (outline gray)",
         shape = "none (fixed)")
lab08 <- paste0(str_wrap(lev_race, 20), "\n(n = ", fmt_n(t08$n[match(lev_race, t08$race_ethnicity)]), ")")
n_out08 <- sum(t08$n_outside_4_10)
p08 <- d %>% mutate(race_lab = factor(race_ethnicity, levels = rev(lev_race), labels = rev(lab08))) %>%
  ggplot(aes(hba1c_pct, race_lab, fill = race_ethnicity)) +
  geom_boxplot(colour = "grey25", outlier.size = 0.7, outlier.alpha = 0.35, outlier.colour = "grey40", linewidth = 0.4, width = 0.65) +
  scale_fill_manual(values = col_race, guide = "none") +
  coord_cartesian(xlim = c(4, 10)) + scale_x_continuous(breaks = 4:10) +
  L("fig08_hba1c_by_race", x = "HbA1c (%)", y = "Race/ethnicity group",
    caption = cap(paste0("n = ", fmt_n(nrow(d)), " rows shown."),
                  paste0("The axis is cut at 4% to 10%; ", n_out08, " values lie outside the view but are included in the box statistics. Boxes: median and quartiles; whiskers reach 1.5 times the interquartile range."))) +
  theme_project() + theme(panel.grid.major.y = element_blank())
save_fig(p08, "fig08_hba1c_by_race", 5.2)

# =====================================================================================================================
# fig10: sub-question 10 -- HbA1c control among diagnosed, by income band and by insurance
# =====================================================================================================================
show_fig("fig10_control_by_group", "SQ10: Among diagnosed adults, how does HbA1c control (under 7%) differ by income band and by insurance?", t10,
         x = "% with HbA1c under 7% (numeric)", y = "group level (income_band or insurance status; factor)", colour = "income_band in the top panel; one neutral color in the insurance panel",
         facet = "panel (income band vs health insurance; rows, free y)")
d10 <- t10 %>% mutate(
  panel = factor(panel, levels = c("Income band", "Insurance")),
  level = factor(level, levels = c(lev_income, "Insured", "Not insured")),
  col = ifelse(panel == "Insurance", col_neutral, col_income[as.character(level)])) %>%
  group_by(panel) %>% arrange(level, .by_group = TRUE) %>% ungroup() %>%
  mutate(lab = paste0(sprintf("%.1f", pct), "%  (n = ", fmt_n(n), ")"))
p10 <- ggplot(d10, aes(pct, fct_rev(level))) +
  geom_segment(aes(x = 0, xend = pct, yend = fct_rev(level)), colour = "grey80", linewidth = 0.5) +
  geom_point(aes(colour = col), size = 4) +
  geom_text(aes(label = lab), hjust = -0.15, size = 3.7, colour = col_ink) +
  scale_colour_identity() +
  scale_x_continuous(limits = c(0, 75), breaks = seq(0, 60, 20), labels = function(x) paste0(x, "%")) +
  facet_grid(panel ~ ., scales = "free_y", space = "free_y") +
  L("fig10_control_by_group", x = "Diagnosed adults with HbA1c under 7% (%)", y = NULL,
    caption = cap(paste0("n = ", fmt_n(nrow(dd)), " diagnosed adults shown in the income panel; ", fmt_n(sum(d10$n[d10$panel == "Insurance"])),
                         " in the insurance panel (", nrow(dd) - sum(d10$n[d10$panel == "Insurance"]), " with unknown insurance left out)."),
                  "HbA1c under 7% is the treatment goal used in this project. Income colors match the other figures.")) +
  theme_project() + theme(panel.grid.major.y = element_blank())
save_fig(p10, "fig10_control_by_group", 4.6)

message("\n06_figures.R: wrote 7 figures (PNG + PDF) to output/figures/")
