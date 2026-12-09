# ------------------------------------------------------------------
# 01_download.R
# Purpose : Download the NHANES August 2021-August 2023 data files (XPT)
#           and their documentation pages (HTM) from CDC into data/raw/
#           under their original file names, and write
#           documentation/data_provenance.md (per-file URL,
#           download time, size, SHA-256, rows, columns).
# Inputs  : CDC URLs listed in `files` below (no keys or passwords).
#           documentation/raw_checksums.csv (SHA-256 recorded on first download;
#           created by this script if absent).
# Outputs : data/raw/<NAME>_L.xpt and data/raw/<NAME>_L.htm
#           documentation/raw_checksums.csv
#           documentation/data_provenance.md (only the block between the
#           FILE_FACTS_START / FILE_FACTS_END markers is rewritten)
# Rule    : Existing files are never overwritten; a file is skipped when
#           it exists and its SHA-256 matches the recorded value.
#           Nothing in data/raw is ever edited after download.
# ------------------------------------------------------------------
library(here)
library(digest)
library(haven)

base <- "https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2021/DataFiles/"
comps <- c("DEMO_L", "DIQ_L", "GHB_L", "BMX_L", "HIQ_L", "HUQ_L", "MCQ_L")
files <- c(paste0(comps, ".xpt"), paste0(comps, ".htm"))

raw_dir <- here("data", "raw")
dir.create(raw_dir, recursive = TRUE, showWarnings = FALSE)
ck_path <- here("documentation", "raw_checksums.csv")
ck <- if (file.exists(ck_path)) read.csv(ck_path, stringsAsFactors = FALSE) else
  data.frame(file = character(), url = character(), downloaded_at = character(),
             size_bytes = numeric(), sha256 = character(), stringsAsFactors = FALSE)

sha <- function(p) digest(file = p, algo = "sha256")
options(timeout = 300)

for (f in files) {
  p <- file.path(raw_dir, f)
  rec <- ck[ck$file == f, ]
  if (file.exists(p) && nrow(rec) == 1 && sha(p) == rec$sha256) {
    message("SKIP (exists, checksum matches): ", f)
    next
  }
  if (file.exists(p)) stop("File exists but is not in checksums.csv or checksum differs: ", f,
                           " - not overwriting; resolve by hand.")
  message("DOWNLOAD: ", f)
  download.file(paste0(base, f), p, mode = "wb", quiet = TRUE)
  ts <- format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z")
  ck <- rbind(ck, data.frame(file = f, url = paste0(base, f), downloaded_at = ts,
                             size_bytes = file.size(p), sha256 = sha(p),
                             stringsAsFactors = FALSE))
}
write.csv(ck, ck_path, row.names = FALSE)

# verify all recorded checksums
stopifnot(all(vapply(ck$file, function(f) sha(file.path(raw_dir, f)), "") == ck$sha256))

# per-file facts table
dims <- lapply(ck$file, function(f) {
  if (grepl("\\.xpt$", f)) {
    d <- read_xpt(file.path(raw_dir, f)); c(nrow(d), ncol(d))
  } else c(NA, NA)
})
ck$rows <- vapply(dims, `[`, 0, 1)
ck$cols <- vapply(dims, `[`, 0, 2)

lines <- c("Written by scripts/01_download.R; do not edit by hand.", "",
           "| File | URL | Downloaded (date-time, zone) | Size (bytes) | SHA-256 | Rows | Columns |",
           "|---|---|---|---|---|---|---|",
           sprintf("| %s | %s | %s | %s | %s | %s | %s |", ck$file, ck$url, ck$downloaded_at,
                   format(ck$size_bytes, scientific = FALSE, trim = TRUE), ck$sha256,
                   ifelse(is.na(ck$rows), "n/a (htm)", ck$rows),
                   ifelse(is.na(ck$cols), "n/a (htm)", ck$cols)))
prov_path <- here("documentation", "data_provenance.md")
prov <- readLines(prov_path)
s <- grep("<!-- FILE_FACTS_START -->", prov, fixed = TRUE)
e <- grep("<!-- FILE_FACTS_END -->", prov, fixed = TRUE)
stopifnot(length(s) == 1, length(e) == 1, s < e)
writeLines(c(prov[1:s], lines[-1], prov[e:length(prov)]), prov_path)
message("Done. Files verified: ", nrow(ck))
