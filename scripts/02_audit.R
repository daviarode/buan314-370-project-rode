# 02_audit.R -- Prompt 5.1, "Audit before touching anything" (report only).
# Purpose: audit the raw NHANES 2021-2023 data as it will be used, before any cleaning.
#          Fixes nothing, drops nothing, recodes nothing, saves no data file.
# Inputs:  data/raw/{DEMO_L,DIQ_L,GHB_L,BMX_L,HIQ_L,HUQ_L,MCQ_L}.xpt (data)
#          data/raw/{...}.htm (CDC codebooks; labels, code meanings, target populations, skip-to items)
# Output:  documentation/data_audit.md (only file written; nothing goes to data/processed)
# Join:    the six other files are left-joined onto DEMO_L by SEQN, in memory.
# Frame:   "analysis frame" = adults aged 20+ (RIDAGEYR >= 20) with non-missing LBXGH.
suppressMessages({library(here); library(haven); library(dplyr)})

raw <- function(f) here("data", "raw", f)
comps <- c("DEMO", "DIQ", "GHB", "BMX", "HIQ", "HUQ", "MCQ")
dat <- setNames(lapply(comps, function(k) read_xpt(raw(paste0(k, "_L.xpt")))), comps)

# ---------- helpers ----------
md_table <- function(df) {
  df[] <- lapply(df, function(x) { x <- as.character(x); x[is.na(x)] <- "NA"; x })
  if (nrow(df) == 0) return("(no rows)")
  c(paste0("| ", paste(names(df), collapse = " | "), " |"),
    paste0("|", paste(rep("---", ncol(df)), collapse = "|"), "|"),
    apply(df, 1, function(r) paste0("| ", paste(r, collapse = " | "), " |")))
}
clean <- function(x) { x <- gsub("<[^>]*>", " ", x); x <- gsub("&nbsp;", " ", x); x <- gsub("&ldquo;|&rdquo;", "\"", x)
  x <- gsub("&lt;", "<", x); x <- gsub("&gt;", ">", x); x <- gsub("&amp;", "&", x)
  trimws(gsub("[[:space:]]+", " ", x)) }
code_html <- list()
for (k in comps) code_html[[k]] <- paste(readLines(raw(paste0(k, "_L.htm")), warn = FALSE), collapse = "\n")
doc_ids <- lapply(code_html, function(h) regmatches(h, gregexpr('(?<=class="vartitle" id=")[A-Za-z0-9_]+', h, perl = TRUE))[[1]])
cb <- function(var) {   # codebook entry (label, target, value table incl. skip-to) for var
  for (k in comps) {
    h <- code_html[[k]]
    p <- regexpr(paste0('<h3 class="vartitle" id="', var, '">'), h, fixed = TRUE)
    if (p > 0) {
      rest <- substring(h, p)
      q <- regexpr('<h3 class="vartitle"', substring(rest, 10), fixed = TRUE)
      blk <- if (q > 0) substr(rest, 1, q + 8) else rest
      lab <- clean(sub("(?s).*SAS Label:[^<]*</dt>\\s*<dd>(.*?)</dd>.*", "\\1", blk, perl = TRUE))
      tg <- clean(sub("(?s).*Target:[^<]*</dt>\\s*<dd>(.*?)</dd>.*", "\\1", blk, perl = TRUE))
      rows <- regmatches(blk, gregexpr("(?s)<tr>.*?</tr>", blk, perl = TRUE))[[1]]
      vals <- do.call(rbind, lapply(rows, function(r) {
        td <- regmatches(r, gregexpr("(?s)<td[^>]*>.*?</td>", r, perl = TRUE))[[1]]
        if (length(td) >= 3) data.frame(code = clean(td[1]), desc = clean(td[2]), n = clean(td[3]),
                                        skip = if (length(td) >= 5) clean(td[5]) else "") }))
      return(list(file = paste0(k, "_L"), label = lab, target = tg, vals = vals))
    }
  }
  NULL
}

# ---------- join (in memory) ----------
base <- dat$DEMO
joined <- Reduce(function(a, k) left_join(a, dat[[k]], by = "SEQN"), setdiff(comps, "DEMO"), base)
src_file <- unlist(lapply(comps, function(k) setNames(rep(paste0(k, "_L"), ncol(dat[[k]])), names(dat[[k]]))))
ad <- joined %>% filter(RIDAGEYR >= 20, !is.na(LBXGH))
N_full <- nrow(joined); N_fr <- nrow(ad)

pv_num <- c("SEQN", "RIDAGEYR", "INDFMPIR", "WTMEC2YR", "WTPH2YR", "LBXGH", "BMXBMI", "SDMVSTRA")
pv_cat <- c("RIAGENDR", "RIDRETH3", "DMDEDUC2", "SDMVPSU", "DIQ010", "DIQ160", "DIQ050", "DIQ070", "HIQ011", "HUQ030")
pv_all <- c("SEQN", "RIAGENDR", "RIDAGEYR", "RIDRETH3", "DMDEDUC2", "INDFMPIR", "WTMEC2YR", "WTPH2YR", "SDMVPSU", "SDMVSTRA",
            "DIQ010", "DIQ160", "DIQ050", "DIQ070", "LBXGH", "BMXBMI", "HIQ011", "HUQ030")
stopifnot(all(pv_all %in% names(joined)), N_full == 11933)
pct <- function(n, d) sprintf("%.1f%%", 100 * n / d)
isn <- function(cond) !is.na(cond) & cond            # TRUE only where condition is TRUE (NA -> FALSE)

out <- c("# Data audit (raw data, before cleaning)", "",
  "Written by `scripts/02_audit.R`. Report only: nothing was fixed, dropped, recoded or saved. No interpretation or recommendations.", "",
  paste0("- Joined file: DEMO_L left-joined with DIQ_L, GHB_L, BMX_L, HIQ_L, HUQ_L, MCQ_L by SEQN, in memory: ", N_full, " rows x ", ncol(joined), " columns."),
  paste0("- Analysis frame (\"frame\"): adults with RIDAGEYR >= 20 and non-missing LBXGH: N = ", N_fr, "."),
  "- Code meanings, labels and target populations are quoted from the CDC .htm codebooks in `data/raw`; UNDOCUMENTED = not in the codebook.",
  "- \"Missing\" = NA (blank in the XPT), including people with no row in the variable's source file. Refused/don't know codes are counted as values, not as missing.", "")

# =====================================================================
# 1. Project variables: summary
# =====================================================================
fmt <- function(x) if (is.numeric(x)) format(round(x, 3), nsmall = 0, trim = TRUE) else as.character(x)
summ <- do.call(rbind, lapply(pv_all, function(v) {
  x <- joined[[v]]; y <- ad[[v]]; info <- cb(v)
  data.frame(Variable = v, File = ifelse(is.null(info), "UNDOCUMENTED", info$file),
    Stored_as = paste0(class(x)[1], "/", typeof(x)),
    Whole_numbers_only = ifelse(all(x[!is.na(x)] == round(x[!is.na(x)])), "yes", "no"),
    Missing_full = paste0(sum(is.na(x)), " (", pct(sum(is.na(x)), N_full), ")"),
    Missing_frame = paste0(sum(is.na(y)), " (", pct(sum(is.na(y)), N_fr), ")"),
    Distinct_full = length(unique(x[!is.na(x)])), Distinct_frame = length(unique(y[!is.na(y)])))
}))
out <- c(out, "## 1. Project variables: summary", "",
  paste0("Missing_full is out of ", N_full, " rows; Missing_frame is out of ", N_fr, " rows. Distinct = distinct non-missing values."), "",
  md_table(summ), "")

# =====================================================================
# 2. Project variables: detail
# =====================================================================
out <- c(out, "## 2. Project variables: detail", "")
for (v in pv_all) {
  x <- joined[[v]]; y <- ad[[v]]; info <- cb(v)
  out <- c(out, paste0("### ", v), "",
    paste0("- CDC label: ", ifelse(is.null(info) || !nzchar(info$label), "UNDOCUMENTED", info$label)),
    paste0("- CDC file: ", ifelse(is.null(info), "UNDOCUMENTED", info$file)),
    paste0("- CDC target population: ", ifelse(is.null(info) || !nzchar(info$target), "UNDOCUMENTED", paste0("\"", info$target, "\""))),
    paste0("- Stored as: ", class(x)[1], " (", typeof(x), ")"),
    paste0("- Missing: full ", sum(is.na(x)), " of ", N_full, " (", pct(sum(is.na(x)), N_full), "); frame ", sum(is.na(y)), " of ", N_fr, " (", pct(sum(is.na(y)), N_fr), ")"),
    paste0("- Distinct non-missing values: full ", length(unique(x[!is.na(x)])), "; frame ", length(unique(y[!is.na(y)]))))
  if (v %in% pv_num) {
    st <- function(z) c(min = min(z, na.rm = TRUE), median = median(z, na.rm = TRUE), mean = mean(z, na.rm = TRUE), max = max(z, na.rm = TRUE))
    sf <- st(x); sr <- st(y)
    out <- c(out, "", md_table(data.frame(Set = c(paste0("full (n non-missing = ", sum(!is.na(x)), ")"), paste0("frame (n non-missing = ", sum(!is.na(y)), ")")),
      min = c(fmt(sf[["min"]]), fmt(sr[["min"]])), median = c(fmt(sf[["median"]]), fmt(sr[["median"]])),
      mean = c(fmt(sf[["mean"]]), fmt(sr[["mean"]])), max = c(fmt(sf[["max"]]), fmt(sr[["max"]])))))
    if (!is.null(info) && !is.null(info$vals)) out <- c(out, "", "CDC value table (as printed; Count = CDC's count in its own file):", "", md_table(info$vals[, c("code", "desc", "n", "skip")]))
  } else {
    key <- function(z) { k <- as.character(z); k[is.na(k)] <- "NA"; k }
    obs_f <- table(key(x)); obs_r <- table(key(y))
    cbv <- if (!is.null(info)) info$vals else data.frame(code = character(), desc = character(), n = character(), skip = character())
    cbv$code[cbv$code == "."] <- "NA"
    range_row <- cbv[grepl(" to ", cbv$code), ]
    codes <- union(cbv$code[!grepl(" to ", cbv$code)], names(obs_f))
    codes <- codes[order(suppressWarnings(as.numeric(ifelse(codes == "NA", Inf, codes))))]
    desc <- vapply(codes, function(cc) {
      i <- match(cc, cbv$code)
      if (!is.na(i)) cbv$desc[i] else if (nrow(range_row) > 0 && cc != "NA") paste0("(within CDC row \"", range_row$code[1], " ", range_row$desc[1], "\")") else "UNDOCUMENTED (no description in CDC table)"
    }, "")
    tb <- data.frame(Code = codes, CDC_meaning = desc,
      CDC_count = ifelse(is.na(match(codes, cbv$code)), "-", cbv$n[match(codes, cbv$code)]),
      Count_full = as.integer(ifelse(codes %in% names(obs_f), obs_f[codes], 0)),
      Count_frame = as.integer(ifelse(codes %in% names(obs_r), obs_r[codes], 0)))
    out <- c(out, "", "Every code (CDC_count = count printed by CDC; Count_full = joined file, 11,933 rows; Count_frame = the 20+ with HbA1c frame):", "", md_table(tb))
  }
  out <- c(out, "")
}

# =====================================================================
# 3. Every other column
# =====================================================================
oth <- setdiff(names(joined), pv_all)
ot <- data.frame(Column = oth, File = src_file[oth],
  Stored_as = vapply(oth, function(n) class(joined[[n]])[1], ""),
  Label_in_XPT = vapply(oth, function(n) { l <- attr(joined[[n]], "label"); if (is.null(l)) "" else l }, ""),
  In_CDC_codebook = ifelse(oth %in% unlist(doc_ids), "yes", "UNDOCUMENTED"),
  Missing_full_n = vapply(oth, function(n) sum(is.na(joined[[n]])), 1L),
  Missing_full_pct = vapply(oth, function(n) sprintf("%.1f", 100 * mean(is.na(joined[[n]]))), ""), row.names = NULL)
out <- c(out, "## 3. Every other column in the seven files", "",
  paste0(length(oth), " columns besides the ", length(pv_all), " project variables (share missing is out of ", N_full, " joined rows; includes people with no row in the source file)."), "",
  md_table(ot), "")

# =====================================================================
# 4. Problems found
# =====================================================================
probs <- list()
ex_md <- function(idx, cols, d = ad) { e <- d[which(idx)[seq_len(min(3, sum(idx)))], unique(c("SEQN", cols)), drop = FALSE]; as.data.frame(e) }
P <- function(title, idx, cols, note = NULL, d = ad, n = NULL) {
  cnt <- if (is.null(n)) sum(idx) else n
  probs[[length(probs) + 1]] <<- list(title = title, n = cnt, note = note, ex = if (sum(idx) > 0) ex_md(idx, cols, d) else NULL)
}
low_hi <- function(z, lo, hi) isn(z < lo | z > hi)

# 4.1 duplicated SEQN
dup_files <- vapply(comps, function(k) sum(duplicated(dat[[k]]$SEQN)), 1L)
P("Duplicated SEQN (rows of the frame whose SEQN appears more than once in the joined file)", joined$SEQN %in% joined$SEQN[duplicated(joined$SEQN)] & joined$SEQN %in% ad$SEQN, "SEQN",
  note = paste0("Duplicated SEQN rows per raw file: ", paste(paste0(comps, "_L ", dup_files), collapse = ", "), "; in joined file: ", sum(duplicated(joined$SEQN)), "; missing SEQN in joined file: ", sum(is.na(joined$SEQN)), "."))
# 4.2 implausible values
P("LBXGH (HbA1c) outside 3-20", low_hi(ad$LBXGH, 3, 20), "LBXGH", note = paste0("Frame LBXGH range: ", min(ad$LBXGH), " to ", max(ad$LBXGH), "."))
P("BMXBMI outside 12-80 (non-missing values only)", low_hi(ad$BMXBMI, 12, 80), "BMXBMI", note = paste0("Frame BMXBMI range: ", min(ad$BMXBMI, na.rm = TRUE), " to ", max(ad$BMXBMI, na.rm = TRUE), "."))
P("RIDAGEYR = 80 (top-coded: CDC \"80 years of age and over\")", isn(ad$RIDAGEYR == 80), "RIDAGEYR", note = paste0("Frame RIDAGEYR range: ", min(ad$RIDAGEYR), " to ", max(ad$RIDAGEYR), "."))
P("INDFMPIR = 5.0 (top-coded: CDC \"Value greater than or equal to 5.00\")", isn(ad$INDFMPIR >= 5), "INDFMPIR", note = paste0("Frame rows with INDFMPIR > 5: ", sum(isn(ad$INDFMPIR > 5)), "."))
P("INDFMPIR = 0 exactly (informational)", isn(ad$INDFMPIR == 0), "INDFMPIR")
P("WTMEC2YR = 0 (CDC: \"Not MEC Examined\") or missing", is.na(ad$WTMEC2YR) | isn(ad$WTMEC2YR == 0), c("WTMEC2YR", "LBXGH"))
P("WTPH2YR missing or 0", is.na(ad$WTPH2YR) | isn(ad$WTPH2YR == 0), c("WTPH2YR", "WTMEC2YR", "LBXGH"))
P("SDMVPSU outside 1-2 or SDMVSTRA missing", !(ad$SDMVPSU %in% 1:2) | is.na(ad$SDMVSTRA), c("SDMVPSU", "SDMVSTRA"))

# 4.3 refused / don't know in every categorical
cat_chk <- c("RIAGENDR", "RIDRETH3", "DMDEDUC2", "DIQ010", "DIQ050", "DIQ070", "DIQ160", "HIQ011", "HUQ030", "SDMVPSU")
rf_note <- character()
for (v in cat_chk) {
  info <- cb(v); vv <- info$vals
  rcodes <- suppressWarnings(as.numeric(vv$code[grepl("Refused|Don't know", vv$desc)]))
  und <- c(7, 9, 77, 99, 777, 999); und <- und[!und %in% suppressWarnings(as.numeric(vv$code))]
  bad <- unique(c(rcodes, und))
  rf_note <- c(rf_note, paste0(v, ": CDC refused/don't-know codes = ", ifelse(length(rcodes), paste(rcodes, collapse = "/"), "none listed"),
                               if (v == "RIDRETH3") "; code 7 here is the CDC category \"Other Race - Including Multi-Racial\", not a refusal" else ""))
  P(paste0(v, " refused / don't know codes (", ifelse(length(bad), paste(bad, collapse = "/"), "none defined"), ")"), ad[[v]] %in% bad, v)
}
# 4.4 DIQ010 borderline
P("DIQ010 = 3 (CDC: \"Borderline\")", isn(ad$DIQ010 == 3), "DIQ010")
P("DIQ010 missing (person has no row in DIQ_L)", is.na(ad$DIQ010), c("DIQ010", "DIQ160"))

# 4.5 skip patterns
ct <- function(a, b) { t <- table(a = ifelse(is.na(ad[[a]]), "NA", ad[[a]]), b = ifelse(is.na(ad[[b]]), "NA", ad[[b]]))
  df <- as.data.frame.matrix(t); names(df) <- paste0(b, "=", names(df)); cbind(setNames(data.frame(rownames(df)), paste0(a, " (rows)")), df) }
for (t in c("DIQ050", "DIQ070", "DIQ160")) {
  P(paste0(t, " answered (not NA) although DIQ010 is not 1 (Yes)"), !is.na(ad[[t]]) & !isn(ad$DIQ010 == 1), c("DIQ010", t))
  P(paste0(t, " missing (NA) although DIQ010 = 1 (Yes)"), is.na(ad[[t]]) & isn(ad$DIQ010 == 1), c("DIQ010", t))
}
P("DIQ160 missing (NA) although DIQ010 = 2 (No) or 3 (Borderline)", is.na(ad$DIQ160) & ad$DIQ010 %in% 2:3, c("DIQ010", "DIQ160"))
P("DIQ070 missing (NA) although DIQ010 = 3 (Borderline)", is.na(ad$DIQ070) & isn(ad$DIQ010 == 3), c("DIQ010", "DIQ070"))
P("DIQ070 answered (not NA) while DIQ050 = 1 (Yes insulin)", !is.na(ad$DIQ070) & isn(ad$DIQ050 == 1), c("DIQ010", "DIQ050", "DIQ070"))
P("DIQ070 missing (NA) while DIQ050 = 2 (No insulin)", is.na(ad$DIQ070) & isn(ad$DIQ050 == 2), c("DIQ010", "DIQ050", "DIQ070"))

# 4.6 HUQ030, HIQ011, income, BMI, education
P("HUQ030 = 3 (CDC: \"There is more than one place\")", isn(ad$HUQ030 == 3), "HUQ030")
P("HIQ011 missing (NA)", is.na(ad$HIQ011), "HIQ011")
P("INDFMPIR missing (NA)", is.na(ad$INDFMPIR), c("INDFMPIR", "RIDAGEYR"))
P("BMXBMI missing (NA)", is.na(ad$BMXBMI), c("BMXBMI", "WTMEC2YR"))
P("DMDEDUC2 missing (NA) in the 20+ frame (CDC target: 20 years and over)", is.na(ad$DMDEDUC2), c("DMDEDUC2", "RIDAGEYR"),
  note = paste0("In the full joined file: DMDEDUC2 non-missing among RIDAGEYR < 20: ", sum(!is.na(joined$DMDEDUC2[joined$RIDAGEYR < 20])), "; missing among RIDAGEYR >= 20: ", sum(is.na(joined$DMDEDUC2[joined$RIDAGEYR >= 20])),
                 "; missing among RIDAGEYR < 20: ", sum(is.na(joined$DMDEDUC2[joined$RIDAGEYR < 20])), " of ", sum(joined$RIDAGEYR < 20), "."))

# 4.7 types and documentation
wrong_type <- pv_cat[pv_cat != "SDMVPSU"]
P("Categorical project variables stored as numeric doubles (count = number of variables, not rows)",
  rep(FALSE, N_fr), "RIAGENDR", n = sum(vapply(wrong_type, function(v) is.numeric(joined[[v]]), TRUE)),
  note = paste0("Stored as ", paste(unique(vapply(wrong_type, function(v) typeof(joined[[v]]), "")), collapse = "/"), " (class ", paste(unique(vapply(wrong_type, function(v) class(joined[[v]])[1], "")), collapse = "/"),
                "): ", paste(wrong_type, collapse = ", "), ". Also numeric: SDMVPSU (design identifier), SDMVSTRA (design identifier), SEQN (identifier). Character columns in the joined file: ",
                { chr <- names(joined)[vapply(joined, is.character, TRUE)]; if (length(chr)) paste(chr, collapse = ", ") else "none" }, ". Sample rows below show the stored values."))
probs[[length(probs)]]$ex <- as.data.frame(ad[1:3, c("SEQN", wrong_type[1:6])])
undoc_cols <- setdiff(names(joined)[names(joined) != "SEQN"], unlist(doc_ids))
P("Columns in the seven files with no entry in the CDC codebooks (count = columns, not rows)", rep(FALSE, N_fr), "SEQN", n = length(undoc_cols),
  note = paste0("Project variables with no codebook entry: ", { u <- pv_all[vapply(pv_all, function(v) is.null(cb(v)), TRUE)]; if (length(u)) paste(u, collapse = ", ") else "none" },
                ". All columns without entry: ", if (length(undoc_cols)) paste(undoc_cols, collapse = ", ") else "none", "."))
# observed codes vs codebook table, and CDC counts vs observed counts
mm <- do.call(rbind, lapply(setdiff(pv_all, c("SEQN")), function(v) {
  info <- cb(v); vv <- info$vals; x <- joined[[v]]
  if (v %in% pv_num || v == "SDMVPSU") return(NULL)
  vv$code[vv$code == "."] <- "NA"; k <- as.character(x); k[is.na(k)] <- "NA"; ot <- table(k)
  cc <- vv[!grepl(" to ", vv$code), ]
  data.frame(Variable = v,
    Observed_codes_not_in_CDC_table = paste(setdiff(names(ot), cc$code), collapse = ","),
    Codes_where_CDC_count_differs_from_joined_count = paste(cc$code[as.numeric(gsub(",", "", cc$n)) != as.integer(ifelse(cc$code %in% names(ot), ot[cc$code], 0))], collapse = ","))
}))
pmm <- list(title = "Observed codes absent from the CDC value table, and codes whose CDC count differs from the joined-file count (full file)", n = sum(mm[[2]] != "" | mm[[3]] != ""),
            note = "Count = number of variables with at least one such code. Table shows every categorical project variable (blank = none). \"NA\" in the last column means the CDC \"Missing\" row count differs from the joined-file NA count (the joined file adds people with no row in the source file, e.g. 189 people absent from DIQ_L).", ex = mm)
probs[[length(probs) + 1]] <- pmm

out <- c(out, "## 4. Problems found", "",
  paste0("Counts are on the frame (adults 20+ with non-missing LBXGH, N = ", N_fr, ") unless the line says otherwise. Examples are the first three matching rows by file order (SEQN with the relevant columns); NA = blank in the data."), "",
  "Refused/don't-know definitions per categorical variable (from the CDC codebook):", "", paste0("- ", rf_note), "",
  "### Summary", "", md_table(data.frame(No = seq_along(probs), Problem = vapply(probs, function(p) p$title, ""), Count_on_frame = vapply(probs, function(p) p$n, 1L))), "",
  "### Detail", "")
for (i in seq_along(probs)) {
  p <- probs[[i]]
  out <- c(out, paste0("#### ", i, ". ", p$title), "", paste0("- Count on frame: ", p$n, " of ", N_fr, " (", pct(p$n, N_fr), ")"))
  if (!is.null(p$note)) out <- c(out, paste0("- ", p$note))
  out <- c(out, "", if (is.null(p$ex)) "Examples: none (count is zero or not row-based)." else c("Examples (up to three rows):", "", md_table(p$ex)), "")
}

# skip-pattern facts
skip_q <- function(v) { info <- cb(v); c(paste0("**", v, "** (", info$label, ")"), paste0("- CDC target population: \"", info$target, "\""),
  "- CDC value table with the Skip to Item column as printed:", "", md_table(info$vals[, c("code", "desc", "n", "skip")]), "") }
out <- c(out, "### Skip-pattern structure (codebook and observed)", "",
  "The CDC codebooks give a target population (age range) and a \"Skip to Item\" column for each variable; they do not state in words which earlier answer routes a person to DIQ050, DIQ070 or DIQ160. Quoted as printed:", "",
  skip_q("DIQ010"), skip_q("DIQ050"), skip_q("DIQ070"), skip_q("DIQ160"), skip_q("DMDEDUC2"),
  "Observed cross-tabs on the frame (rows = DIQ010 code, NA = blank):", "",
  md_table(ct("DIQ010", "DIQ050")), "", md_table(ct("DIQ010", "DIQ070")), "", md_table(ct("DIQ010", "DIQ160")), "",
  "DIQ050 by DIQ070 on the frame:", "", md_table(ct("DIQ050", "DIQ070")), "",
  "Observed in the full joined file (all ages), non-NA counts by age group:", "",
  md_table(data.frame(Variable = c("DIQ050", "DIQ070", "DIQ160", "DMDEDUC2"),
    Age_under_12 = vapply(c("DIQ050", "DIQ070", "DIQ160", "DMDEDUC2"), function(v) sum(!is.na(joined[[v]]) & joined$RIDAGEYR < 12), 1L),
    Age_12_to_19 = vapply(c("DIQ050", "DIQ070", "DIQ160", "DMDEDUC2"), function(v) sum(!is.na(joined[[v]]) & joined$RIDAGEYR >= 12 & joined$RIDAGEYR < 20), 1L),
    Age_20_plus = vapply(c("DIQ050", "DIQ070", "DIQ160", "DMDEDUC2"), function(v) sum(!is.na(joined[[v]]) & joined$RIDAGEYR >= 20), 1L))), "")

# =====================================================================
# 5. Complete-case loss
# =====================================================================
cc_defs <- list(
  RIDAGEYR = list(na = is.na(ad$RIDAGEYR), sp = rep(FALSE, N_fr)),
  RIAGENDR = list(na = is.na(ad$RIAGENDR), sp = !is.na(ad$RIAGENDR) & !ad$RIAGENDR %in% 1:2),
  RIDRETH3 = list(na = is.na(ad$RIDRETH3), sp = rep(FALSE, N_fr)),
  INDFMPIR = list(na = is.na(ad$INDFMPIR), sp = rep(FALSE, N_fr)),
  BMXBMI = list(na = is.na(ad$BMXBMI), sp = rep(FALSE, N_fr)),
  HIQ011 = list(na = is.na(ad$HIQ011), sp = !is.na(ad$HIQ011) & !ad$HIQ011 %in% 1:2),
  HUQ030 = list(na = is.na(ad$HUQ030), sp = !is.na(ad$HUQ030) & !ad$HUQ030 %in% 1:2),
  DIQ010 = list(na = is.na(ad$DIQ010), sp = !is.na(ad$DIQ010) & !ad$DIQ010 %in% 1:2))
lost_strict <- Reduce(`|`, lapply(cc_defs, function(d) d$na | d$sp))
lost_na <- Reduce(`|`, lapply(cc_defs, function(d) d$na))
ccdf <- data.frame(Variable = names(cc_defs),
  Lost_alone_total = vapply(cc_defs, function(d) sum(d$na | d$sp), 1L),
  Of_which_NA = vapply(cc_defs, function(d) sum(d$na), 1L),
  Of_which_special_code = vapply(cc_defs, function(d) sum(d$sp), 1L), row.names = NULL)
ccdf$Share_of_frame <- pct(ccdf$Lost_alone_total, N_fr)
ccdf$Special_codes_counted <- c("-", "any value not 1/2", "-", "-", "-", "7, 9 (any value not 1/2)", "3, 7, 9 (any value not 1/2)", "3, 7, 9 (any value not 1/2)")
cc_ex <- as.data.frame(ad[which(lost_strict)[1:3], c("SEQN", "RIDAGEYR", "RIAGENDR", "RIDRETH3", "INDFMPIR", "BMXBMI", "HIQ011", "HUQ030", "DIQ010")])
out <- c(out, "## 5. Complete-case loss on the frame", "",
  "Complete case on: RIDAGEYR, RIAGENDR, RIDRETH3, INDFMPIR, BMXBMI, HIQ011, HUQ030, DIQ010 (yes/no). \"Strict\" treats a row as incomplete if the value is NA or is not a substantive yes/no category (HIQ011, HUQ030, DIQ010 must be 1 or 2; RIAGENDR 1 or 2). \"NA-only\" counts only blanks (all coded values kept).", "",
  md_table(ccdf), "",
  paste0("- Rows lost by the combined strict filter: ", sum(lost_strict), " of ", N_fr, " (", pct(sum(lost_strict), N_fr), "); rows kept: ", N_fr - sum(lost_strict), "."),
  paste0("- Rows lost by the combined NA-only filter: ", sum(lost_na), " of ", N_fr, " (", pct(sum(lost_na), N_fr), "); rows kept: ", N_fr - sum(lost_na), "."),
  "- Rows kept/lost by the combined strict filter, by DIQ010 code: ", "",
  md_table(as.data.frame(table(DIQ010 = ifelse(is.na(ad$DIQ010), "NA", ad$DIQ010), lost_strict = ifelse(lost_strict, "lost", "kept")))), "",
  "Three example lost rows (strict filter):", "", md_table(cc_ex), "")

writeLines(out, here("documentation", "data_audit.md"))
cat("wrote documentation/data_audit.md;", N_full, "rows joined;", N_fr, "in frame\n")
