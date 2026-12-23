# Share of US adults who have ever used ChatGPT, from the Wave 164 file of the American Trends Panel.
# Written for the census project from the published questionnaire and topline. No code of the survey house was found.
#
#   Rscript code/share.R <W164 .zip or .sav> <output folder> [weight=NAME] [form=NAME]
#
# Writes <output folder>/table.tsv (each computed share beside the printed one) and <output folder>/checks.txt.
# Needs the R package haven. Base for the main number: everyone in Form 1, including those never asked GPTUSE
# because they had heard nothing about ChatGPT, and those with no answer (topline, page 2).

suppressPackageStartupMessages(library(haven))
WAVE <- "W164"
arg  <- commandArgs(trailingOnly = TRUE)
opt  <- grep("^(weight|form)=", arg, value = TRUE)
arg  <- setdiff(arg, opt)
if (length(arg) != 2) stop("usage: Rscript code/share.R <zip or sav> <output folder> [weight=NAME] [form=NAME]")
get_opt <- function(k) { v <- sub("^[a-z]+=", "", grep(paste0("^", k, "="), opt, value = TRUE)); if (length(v)) v[1] else NULL }
input <- normalizePath(arg[1], mustWork = TRUE)
outdir <- arg[2]
dir.create(outdir, showWarnings = FALSE, recursive = TRUE)

# 1. The data file. A zip is opened in a new empty folder and must hold exactly one .sav file.
sav <- input
if (grepl("\\.zip$", input, ignore.case = TRUE)) {
  box <- tempfile("w164_"); dir.create(box)
  inside <- unzip(input, list = TRUE)$Name
  one <- grep("\\.sav$", inside, value = TRUE, ignore.case = TRUE)
  one <- one[!grepl("^__MACOSX|/\\._", one)]
  if (length(one) != 1) stop("the zip holds ", length(one), " .sav files: ", paste(inside, collapse = "; "))
  sav <- unzip(input, files = one, exdir = box, junkpaths = TRUE)
}
# user_na = TRUE keeps the "no answer" code. Without it a code declared missing in SPSS looks like "not asked".
d <- read_sav(sav, user_na = TRUE)

# 2. The columns. A name is the questionnaire's name, alone or with the wave's suffix. No guess: one match or stop.
# A column that only the side checks need may be absent: the check is then skipped and named in checks.txt.
find_col <- function(base, given = NULL, side = FALSE) {
  if (!is.null(given)) { if (!given %in% names(d)) stop("no column ", given); return(given) }
  hit <- grep(paste0("^(", base, ")(_", WAVE, ")?$"), names(d), value = TRUE, ignore.case = TRUE)
  if (length(hit) == 0 && side) return(NA)
  if (length(hit) != 1) {
    near <- grep("GPT|FORM|WEIGHT|WGT|AGECAT|EMPLSIT", names(d), value = TRUE, ignore.case = TRUE)
    stop("column ", base, ": ", length(hit), " matches. Columns with a similar name: ", paste(near, collapse = ", "))
  }
  hit
}
col <- c(weight = find_col("WEIGHT", get_opt("weight")), form = find_col("X_?FORM|FORM", get_opt("form")),
         gpt1 = find_col("GPT1"), gptuse = find_col("GPTUSE"), gpt2a = find_col("GPT2_?a", side = TRUE), gpt2b = find_col("GPT2_?b", side = TRUE),
         gpt2c = find_col("GPT2_?c", side = TRUE), emplsit = find_col("EMPLSIT", side = TRUE), age = find_col("F_AGECAT", side = TRUE))
num <- function(k) if (is.na(col[[k]])) NULL else as.numeric(zap_labels(zap_missing_keep(d[[col[[k]]]])))
zap_missing_keep <- function(x) { attr(x, "na_values") <- NULL; attr(x, "na_range") <- NULL; class(x) <- setdiff(class(x), "haven_labelled_spss"); x }
v <- lapply(setNames(names(col), names(col)), num)

# 3. The codes must mean what the questionnaire says: 1 is yes (used), 1 and 2 are a lot and a little (heard).
label_of <- function(k, code) { l <- attr(d[[col[[k]]]], "labels"); if (is.null(l)) NA else names(l)[match(code, l)] }
need <- list(c("gptuse", 1, "^yes"), c("gptuse", 2, "^no"), c("gpt1", 1, "a lot"), c("gpt1", 2, "a little"),
             c("gpt1", 3, "nothing"), c("form", 1, "1"), c("age", 1, "18"))
for (n in need) {
  if (is.na(col[[n[1]]])) next
  got <- label_of(n[1], as.numeric(n[2]))
  if (n[1] == "form" && is.na(got) && all(v$form %in% 1:2)) next   # an unlabelled flag with the questionnaire's codes
  if (is.na(got) || !grepl(n[3], got, ignore.case = TRUE)) stop("code ", n[2], " of ", col[[n[1]]], " is labelled '", got, "'")
}
if (anyNA(v$weight) || any(v$weight < 0)) stop("the weight has missing or negative values")
if (anyNA(v$form)) stop("the form flag has missing values")

# 4. Routing: GPTUSE answered only by Form 1 respondents who had heard a lot or a little.
heard <- v$gpt1 %in% 1:2
asked <- !is.na(v$gptuse)
if (any(asked & !(heard & v$form == 1)) || any(!asked & heard & v$form == 1)) stop("GPTUSE is not routed as the questionnaire says")

# 5. One question in the topline's rows: yes, no, no answer, heard nothing, no answer to GPT1.
rows <- function(q) ifelse(v$gpt1 %in% 3, "heard nothing", ifelse(!heard, "no answer to GPT1",
        ifelse(q %in% 1, "yes", ifelse(q %in% 2, "no", "no answer"))))
gpt1_rows <- ifelse(v$gpt1 %in% 1, "a lot", ifelse(v$gpt1 %in% 2, "a little", ifelse(v$gpt1 %in% 3, "nothing at all", "no answer")))
out <- NULL
add <- function(item, r, base, printed, n_printed) {
  for (k in names(printed)) {
    share <- 100 * sum(v$weight[base & r == k]) / sum(v$weight[base])
    p <- printed[[k]]
    ok <- if (p == "*") share < 0.5 else floor(share + 0.5 + 1e-9) == as.numeric(p)
    out <<- rbind(out, data.frame(item = item, row = k, n = sum(base), n_printed = n_printed, computed = share,
      unweighted = 100 * mean(r[base] == k), printed = p, share_agrees = ok, n_agrees = if (is.na(n_printed)) NA else sum(base) == n_printed))
  }
}
f1 <- v$form == 1; f2 <- v$form == 2
didnot <- function(q) { r <- rows(q); ifelse(r %in% c("heard nothing", "no answer to GPT1"), "did not receive", r) }
add("GPTUSE", rows(v$gptuse), f1, c(yes = "34", no = "46", "no answer" = "*", "heard nothing" = "20", "no answer to GPT1" = "*"), 2542)
add("GPT1", gpt1_rows, rep(TRUE, nrow(d)), c("a lot" = "34", "a little" = "46", "nothing at all" = "20", "no answer" = "*"), 5123)
if (!is.null(v$gpt2a)) add("GPT2a", didnot(v$gpt2a), f2, c(yes = "22", no = "57", "no answer" = "*", "did not receive" = "21"), 2581)
if (!is.null(v$gpt2b)) add("GPT2b", didnot(v$gpt2b), f2, c(yes = "26", no = "53", "no answer" = "*", "did not receive" = "21"), 2581)
if (!is.null(v$gpt2c) && !is.null(v$emplsit)) add("GPT2c, workers", didnot(v$gpt2c), f2 & v$emplsit %in% 1:2, c(yes = "28", no = "56", "no answer" = "*", "did not receive" = "15"), 1551)
if (!is.null(v$age)) add("GPTUSE, ages 18 to 29", rows(v$gptuse), f1 & v$age %in% 1, c(yes = "58"), NA)
write.table(out, file.path(outdir, "table.tsv"), sep = "\t", quote = FALSE, row.names = FALSE)

# 6. The verdict on the main number, by the plan's rule.
m <- out[1, ]
band <- abs(m$computed / 34 - 1) <= 0.04
verdict <- if (m$share_agrees && m$n_agrees) "MATCH" else if (band) "INSIDE 4 PERCENT, BUT THE ROUNDED SHARE OR THE BASE DIFFERS: ASK" else "MISS"
made_up <- grepl("MADE-UP", basename(input))
writeLines(c(if (made_up) "MADE UP, FOR EXECUTION ONLY",
  paste("input:", basename(input)), paste("columns:", paste(names(col), col, sep = "=", collapse = ", ")),
  if (anyNA(col)) paste("side checks skipped, column absent:", paste(names(col)[is.na(col)], collapse = ", ")),
  sprintf("main number: %.2f percent of Form 1 (n = %d); printed 34 (n = 2542)", m$computed, m$n),
  paste("verdict:", verdict),
  sprintf("all printed shares: %d of %d agree at the printed rounding", sum(out$share_agrees), nrow(out)),
  sprintf("printed bases: %d of %d agree", sum(tapply(out$n_agrees, out$item, all), na.rm = TRUE), sum(tapply(!is.na(out$n_agrees), out$item, all)))),
  file.path(outdir, "checks.txt"))
cat("verdict:", verdict, "\n")
