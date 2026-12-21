# 00_draft.R -- reads the student's own writing out of report/draft/report_draft.md. Loaded by 08 and 09, not run alone.
# How   : each section of the draft is compared with the blank template (scripts/templates/report_draft_template.md).
#         Every line that is not in the template is the student's text. The words are never changed.
# Inputs: report/draft/report_draft.md, scripts/templates/report_draft_template.md, documentation/proposal.md
suppressMessages(library(here))

draft_key <- function(h) {                                   # heading line -> short key
  h <- sub("^#+\\s*", "", h)
  if (grepl("^[0-9]+(\\.[0-9]+)?", h)) return(sub("^([0-9]+(\\.[0-9]+)?).*$", "\\1", h))
  if (grepl("^Title", h)) return("title")
  if (grepl("^Executive", h)) return("exec")
  if (grepl("^Appendices", h)) return("appc")
  if (grepl("^References", h)) return("refs")
  "other"
}
draft_sections <- function(path) {
  l <- readLines(path, encoding = "UTF-8", warn = FALSE)
  is_h <- grepl("^#{1,3} ", l); key <- "other"; out <- list()
  for (i in seq_along(l)) { if (is_h[i]) key <- draft_key(l[i]) else out[[key]] <- c(out[[key]], l[i]) }
  out
}
student_text <- function() {                                 # named list: key -> character vector of lines ("" = paragraph break)
  mine <- draft_sections(here("report", "draft", "report_draft.md"))
  blank <- draft_sections(here("scripts", "templates", "report_draft_template.md"))
  keys <- setdiff(names(blank), "other")
  res <- lapply(setNames(keys, keys), function(k) {
    x <- mine[[k]]; if (is.null(x)) return(character(0))
    known <- trimws(blank[[k]]); known <- known[nzchar(known)]
    x <- x[!(trimws(x) %in% known)]
    x <- sub("^.*YOUR TEXT[^*]*\\*\\*:?\\s*", "", x)         # text typed on the marker line itself
    x <- x[!grepl("^\\s*---\\s*$", x)]
    keep <- which(nzchar(trimws(x))); if (!length(keep)) return(character(0))
    x[min(keep):max(keep)]
  })
  res
}
proposal_statement <- function(name) {                       # the student's statement under "### Descriptive" etc.
  l <- readLines(here("documentation", "proposal.md"), encoding = "UTF-8", warn = FALSE)
  i <- which(l == paste("###", name))[1]; rest <- l[(i + 1):length(l)]
  rest <- rest[seq_len(which(grepl("^#", rest))[1] - 1)]
  paste(rest[nzchar(trimws(rest))], collapse = " ")
}
# ---- light Markdown -> LaTeX / HTML (paragraphs, lists, bold, italic). Characters are escaped; wording is untouched. ----
tex_escape <- function(x) {
  x <- gsub("\\", "\001", x, fixed = TRUE)
  x <- gsub("([&%$#_{}])", "\\\\\\1", x)
  x <- gsub("\001", "\\textbackslash{}", x, fixed = TRUE)
  x <- gsub("~", "\\textasciitilde{}", x, fixed = TRUE); x <- gsub("^", "\\textasciicircum{}", x, fixed = TRUE)
  x <- gsub("<", "\\textless{}", x, fixed = TRUE); x <- gsub(">", "\\textgreater{}", x, fixed = TRUE)
  for (p in list(c("\u2265", "$\\geq$"), c("\u2264", "$\\leq$"), c("\u2212", "$-$"), c("\u00d7", "$\\times$"), c("\u00b2", "$^2$"),
                 c("\u2192", "$\\rightarrow$"), c("\u2013", "--"), c("\u2014", "---"), c("\u2019", "'"), c("\u2018", "`"),
                 c("\u201c", "``"), c("\u201d", "''"), c("\u2026", "\\ldots{}"), c("\u2248", "$\\approx$"), c("\u00a0", "~")))
    x <- gsub(p[1], p[2], x, fixed = TRUE)
  gsub("(^|[ (])\"([^\"]*)\"", "\\1``\\2''", x)
}
html_escape <- function(x) gsub(">", "&gt;", gsub("<", "&lt;", gsub("&", "&amp;", x, fixed = TRUE), fixed = TRUE), fixed = TRUE)
md_blocks <- function(lines) {                               # -> list of list(type = "p"/"ul"/"ol", items = ...)
  out <- list(); cur <- NULL
  push <- function() { if (!is.null(cur)) out[[length(out) + 1]] <<- cur; cur <<- NULL }
  for (l in lines) {
    t <- trimws(l)
    if (!nzchar(t)) { push(); next }
    ty <- if (grepl("^[-*] ", t)) "ul" else if (grepl("^[0-9]+[.)] ", t)) "ol" else "p"
    if (ty == "p") { if (is.null(cur)) cur <- list(type = "p", items = t) else cur$items[length(cur$items)] <- paste(cur$items[length(cur$items)], t) }
    else { it <- sub("^([-*]|[0-9]+[.)]) ", "", t); if (!is.null(cur) && cur$type == ty) cur$items <- c(cur$items, it) else { push(); cur <- list(type = ty, items = it) } }
  }
  push(); out
}
md_to_tex <- function(lines) {
  inl <- function(x) { x <- tex_escape(x); x <- gsub("\\*\\*([^*]+)\\*\\*", "\\\\textbf{\\1}", x); gsub("\\*([^*]+)\\*", "\\\\emph{\\1}", x) }
  paste(vapply(md_blocks(lines), function(b) switch(b$type, p = inl(b$items),
    paste0("\\begin{", c(ul = "itemize", ol = "enumerate")[b$type], "}\n", paste0("\\item ", inl(b$items), collapse = "\n"), "\n\\end{", c(ul = "itemize", ol = "enumerate")[b$type], "}")), ""), collapse = "\n\n")
}
md_to_html <- function(lines) {
  inl <- function(x) { x <- html_escape(x); x <- gsub("\\*\\*([^*]+)\\*\\*", "<strong>\\1</strong>", x); gsub("\\*([^*]+)\\*", "<em>\\1</em>", x) }
  paste(vapply(md_blocks(lines), function(b) if (b$type == "p") paste0("<p>", inl(b$items), "</p>") else
    paste0("<", b$type, ">", paste0("<li>", inl(b$items), "</li>", collapse = ""), "</", b$type, ">"), ""), collapse = "\n")
}
