# 00_style.R -- one visual style and one fixed color per category for every project figure (course Part 7).
# Purpose : define theme_project(), the named color vectors, and a small helper for saving figures; write docs/colors.json so
#           the HTML report (docs/index.html) can use exactly the same hex codes.
# Inputs  : none
# Outputs : docs/colors.json (category -> hex, every palette); output/figures/fig00_palette.png and .pdf (6.5 in wide)
# Use     : source(here::here("scripts", "00_style.R")) at the top of every figure script. Sourcing is quick and prints a CVD check.
suppressMessages({library(here); library(tidyverse); library(jsonlite)})

# ---------- fixed category orders (the same order in every figure) ----------
lev_income <- c("Below 1.3", "1.3 to under 3.5", "3.5 and above", "Not reported")   # low -> high, then Not reported
lev_race   <- c("Mexican American", "Other Hispanic", "Non-Hispanic White", "Non-Hispanic Black",
                "Non-Hispanic Asian", "Other Race - Including Multi-Racial")
lev_age    <- c("20-29", "30-39", "40-49", "50-59", "60-69", "70-79", "80+")
lev_diag   <- c("No", "Yes")

# ---------- colors ----------
# Race/ethnicity: six of the eight Okabe-Ito colors (Okabe & Ito 2008, designed to be distinguishable under the common color-vision deficiencies).
col_race <- c("Mexican American" = "#E69F00", "Other Hispanic" = "#CC79A7", "Non-Hispanic White" = "#56B4E9",
              "Non-Hispanic Black" = "#D55E00", "Non-Hispanic Asian" = "#009E73",
              "Other Race - Including Multi-Racial" = "#0072B2")
# Income band: ordered, dark -> light (purple, blue, olive), so the order is visible in lightness as well as hue; "Not reported" is neutral gray.
col_income <- c("Below 1.3" = "#4B0F6B", "1.3 to under 3.5" = "#2F7FBF", "3.5 and above" = "#A3A500", "Not reported" = "#9A9A9A")
# Diagnosed: a dark red (Yes) against a pale cool gray-blue (No); they differ strongly in lightness, which survives any color-vision deficiency.
col_diagnosed <- c("No" = "#9DB4C0", "Yes" = "#B2182B")
# Neutral single color for charts with no color variable (histogram, insurance panel) and for lines/annotations.
col_neutral <- "#6B7785"
col_ink     <- "#222222"

palettes <- list(income_band = col_income, race_ethnicity = col_race, diagnosed = col_diagnosed, neutral = c(neutral = col_neutral, ink = col_ink))
dir.create(here("docs"), showWarnings = FALSE)
write_json(palettes, here("docs", "colors.json"), pretty = TRUE, auto_unbox = TRUE)

# ---------- theme ----------
theme_project <- function(base_size = 12) {
  theme_minimal(base_size = base_size) %+replace%
    theme(
      plot.background  = element_rect(fill = "white", colour = NA),
      panel.background = element_rect(fill = "white", colour = NA),
      panel.grid.major = element_line(colour = "grey88", linewidth = 0.35),
      panel.grid.minor = element_blank(),
      plot.title    = element_text(face = "bold", hjust = 0, vjust = 1, size = base_size, lineheight = 1.05, margin = margin(b = 3)),
      plot.subtitle = element_text(hjust = 0, vjust = 1, size = base_size - 2, colour = "grey25", margin = margin(b = 6)),
      plot.caption  = element_text(hjust = 0, vjust = 1, size = 9, colour = "grey30", lineheight = 1.05, margin = margin(t = 8)),
      plot.title.position = "plot", plot.caption.position = "plot",
      axis.title  = element_text(size = base_size - 1),
      axis.text   = element_text(size = base_size - 2, colour = "grey15"),
      strip.text  = element_text(face = "bold", hjust = 0, size = base_size - 1),
      legend.position = "bottom", legend.title = element_text(size = base_size - 2, face = "bold"),
      legend.text = element_text(size = base_size - 2),
      plot.margin = margin(8, 12, 8, 8)
    )
}

# ---------- saving: PNG at 300 dpi and PDF, 6.5 in wide (cairo is not assumed: PDF uses the base pdf device) ----------
save_fig <- function(p, name, height = 4.5) {
  dir.create(here("output", "figures"), showWarnings = FALSE, recursive = TRUE)
  png_dev <- if (requireNamespace("ragg", quietly = TRUE)) ragg::agg_png else "png"
  ggsave(here("output", "figures", paste0(name, ".png")), p, width = 6.5, height = height, dpi = 300, bg = "white", device = png_dev)
  ggsave(here("output", "figures", paste0(name, ".pdf")), p, width = 6.5, height = height, bg = "white", device = pdf)
  invisible(p)
}

# ---------- color-vision-deficiency check ----------
# Method: each hex color is converted to linear RGB, passed through the Machado, Oliveira & Fernandes (2009) matrices for full
# deuteranopia and protanopia (severity 1.0) and back; then the smallest pairwise CIE2000 color difference (deltaE) within each palette
# is computed (farver package, already installed). Rule of thumb: deltaE >= 10 is comfortably distinguishable for filled marks.
# Okabe-Ito is additionally designed for CVD. The result is printed every time this file is sourced.
sim_cvd <- function(hex, type = c("deutan", "protan")) {
  type <- match.arg(type)
  M <- if (type == "deutan") matrix(c(0.367322, 0.860646, -0.227968, 0.280085, 0.672501, 0.047413, -0.011820, 0.042940, 0.968881), 3, byrow = TRUE)
       else                  matrix(c(0.152286, 1.052583, -0.204868, 0.114503, 0.786281, 0.099216, -0.003882, -0.048116, 1.051998), 3, byrow = TRUE)
  rgb <- t(col2rgb(hex)) / 255
  lin <- ifelse(rgb <= 0.04045, rgb / 12.92, ((rgb + 0.055) / 1.055)^2.4)
  out <- pmin(pmax(lin %*% t(M), 0), 1)
  srgb <- ifelse(out <= 0.0031308, out * 12.92, 1.055 * out^(1 / 2.4) - 0.055)
  rgb(srgb[, 1], srgb[, 2], srgb[, 3])
}
min_de <- function(hex) {
  lab <- farver::decode_colour(hex, to = "lab")
  m <- farver::compare_colour(lab, lab, from_space = "lab", method = "cie2000"); diag(m) <- NA
  round(min(m, na.rm = TRUE), 1)
}
cvd_check <- function(pal) tibble(normal = min_de(pal), deutan = min_de(sim_cvd(pal, "deutan")), protan = min_de(sim_cvd(pal, "protan")))
cvd_table <- bind_rows(income_band = cvd_check(col_income), race_ethnicity = cvd_check(col_race), diagnosed = cvd_check(col_diagnosed), .id = "palette")
message("Smallest pairwise CIE2000 deltaE within each palette (normal vision / simulated deuteranopia / protanopia):")
print(as.data.frame(cvd_table))

# ---------- sample figure: every category in its color (only when this file is run directly, not when sourced) ----------
if (sys.nframe() == 0) {
  sw <- bind_rows(tibble(palette = "Income band", category = names(col_income), hex = col_income),
                  tibble(palette = "Race", category = names(col_race), hex = col_race),
                  tibble(palette = "Diagnosed", category = names(col_diagnosed), hex = col_diagnosed)) %>%
    mutate(palette = factor(palette, levels = unique(palette)), category = factor(category, levels = rev(unique(category))))
  p <- ggplot(sw, aes(x = 1, y = category, fill = category)) +
    geom_tile(width = 0.9, height = 0.8) + geom_text(aes(x = 1.55, label = hex), hjust = 0, size = 3.6, colour = "grey25") +
    facet_grid(palette ~ ., scales = "free_y", space = "free_y") +
    scale_fill_manual(values = c(col_income, col_race, col_diagnosed), guide = "none") +
    scale_x_continuous(limits = c(0.5, 2.3), breaks = NULL) +
    labs(title = "Each category has one fixed color in every figure", x = NULL, y = NULL,
         caption = "Colors are defined once in scripts/00_style.R and written to docs/colors.json for the HTML report.\nSource: project style guide (no data shown).") +
    theme_project() + theme(panel.grid = element_blank(), strip.text.y = element_text(angle = 270, size = 9))
  save_fig(p, "fig00_palette", height = 4.8)
  message("00_style.R: wrote docs/colors.json and output/figures/fig00_palette.png/.pdf")
}
