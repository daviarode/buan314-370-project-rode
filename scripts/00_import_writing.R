# 00_import_writing.R -- run by hand after the student edits their Google Doc ("My diabetes report (BUAN 314)").
# Purpose: copy the student's text, word for word, into report/draft/report_draft.md, which scripts 08 and 09 read.
# Use    : export the Google Doc as plain text, then  Rscript scripts/00_import_writing.R <exported .txt> [output .md]
# Inputs : the exported text; scripts/templates/my_report_blank.txt (the same export before any typing); the blank draft template
# Output : report/draft/report_draft.md. Edits to headings, captions or notes are printed so they can be applied by hand.
# Not part of run_all.R: the draft it writes is saved in the repository.
suppressMessages(library(here))
a <- commandArgs(TRUE); stopifnot(length(a) >= 1); dest <- if (length(a) > 1) a[2] else here("report", "draft", "report_draft.md")
rd <- function(p) { x <- readLines(p, encoding = "UTF-8", warn = FALSE); x <- unlist(strsplit(x, "\u2028", fixed = TRUE)); x <- trimws(gsub("[\ufffc\ufeff\u00a0]", " ", x)); x[nzchar(x)] }
old <- rd(here("scripts", "templates", "my_report_blank.txt")); new <- rd(a[1])
f1 <- tempfile(); f2 <- tempfile(); writeLines(old, f1, useBytes = TRUE); writeLines(new, f2, useBytes = TRUE)
df <- suppressWarnings(system2("diff", c("-U", "100000", f1, f2), stdout = TRUE)); Encoding(df) <- "UTF-8"
if (!length(df)) { message("Nothing has been typed yet."); quit(save = "no") }
df <- df[-(1:3)]; tag <- substr(df, 1, 1); txt <- substring(df, 2)
key_of <- function(h) if (h == "Title page") "title" else if (grepl("^Executive summary", h)) "exec" else if (h == "References") "refs" else if (h == "Appendices") "appc" else if (grepl("^([1-36-8]\\. |[45]\\.( |[1-9] ))[A-Z]", h)) sub("^([1-8](\\.[1-9])?).*$", "\\1", h) else NA
slot <- function(x) grepl("^\\[WRITE HERE", x); text <- list(); edits <- character(); key <- "title"; i <- 1
while (i <= length(df)) {
  if (tag[i] == " ") { k <- key_of(txt[i]); if (!is.na(k)) key <- k; i <- i + 1; next }
  j <- i; while (j <= length(df) && tag[j] != " ") j <- j + 1
  m <- txt[i:(j - 1)][tag[i:(j - 1)] == "-"]; p <- txt[i:(j - 1)][tag[i:(j - 1)] == "+"]; at <- key
  for (x in m) { k <- key_of(x); if (!is.na(k)) { key <- k; if (!any(slot(m))) at <- k } ; if (slot(x)) at <- key
    else { s <- if (length(p)) as.vector(adist(x, p)) / pmax(nchar(x), nchar(p)) else 1
      if (min(s) < 0.5) { edits <- c(edits, sprintf("  was: %s\n  now: %s", x, p[which.min(s)])); p <- p[-which.min(s)] } else edits <- c(edits, paste("  removed:", x)) } }
  p <- trimws(sub("\\[WRITE HERE[^]]*\\]", "", p)); p <- p[nzchar(p)]; p <- sub("^[*\u2022\u25e6\u25aa\u2043\u25cf\u25cb\u25a0]\\s+", "- ", p); p <- sub("^([0-9]+[.)])\\s+", "\\1 ", p)
  st <- grepl("^- (Descriptive|Predictive|Prescriptive): ", p)                       # the statements belong in documentation/proposal.md
  if (any(st)) { edits <- c(edits, paste("  statement, copy to proposal.md:", p[st])); p <- p[!st] }
  text[[at]] <- c(text[[at]], p); i <- j
}
source(here("scripts", "00_draft.R")); tpl <- readLines(here("scripts", "templates", "report_draft_template.md"), encoding = "UTF-8"); out <- character(); k <- "other"
for (l in tpl) { if (grepl("^#{1,3} ", l)) k <- draft_key(l)
  if (startsWith(l, "- \u270d\ufe0f") && length(text[[k]])) { t <- text[[k]]; li <- grepl("^(- |[0-9]+[.)] )", t); gap <- c(FALSE, !(li[-1] & li[-length(li)])); out <- c(out, "", unlist(Map(function(g, z) if (g) c("", z) else z, gap, t)), ""); text[[k]] <- NULL } else out <- c(out, l) }
writeLines(enc2utf8(out), dest, useBytes = TRUE)
if (length(text)) message("NOT PLACED, check by hand: ", paste(names(text), collapse = ", "))
if (length(edits)) message("Changed headings, captions or notes (not applied automatically):\n", paste(edits, collapse = "\n"))
message("Draft updated.")
