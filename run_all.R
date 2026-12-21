# run_all.R: master script. Runs every numbered script in order from a clean session.
# Usage (from the project folder):  Rscript run_all.R
if (file.exists("renv/activate.R")) source("renv/activate.R")
scripts <- c(
  "01_download.R", "01b_inspect_and_screen.R", "02_audit.R", "03_clean.R", "03b_codebook.R", "04_validate.R",
  "05_eda_tables.R", "06_figures.R", "07_models.R",
  "08_report_assets.R", "09_export_html_data.R"
)
t0 <- Sys.time()
for (s in scripts) {
  message(sprintf("[%s] running %s", format(Sys.time(), "%H:%M:%S"), s))
  callr_env <- new.env()
  sys.source(file.path("scripts", s), envir = callr_env)
  message(sprintf("  done: %s", s))
}
message(sprintf("All scripts finished in %.1f seconds.", as.numeric(difftime(Sys.time(), t0, units = "secs"))))
