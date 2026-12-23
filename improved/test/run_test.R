# Test of code/share.R on made-up files. MADE UP, FOR EXECUTION ONLY.
# Run from the top folder: Rscript test/run_test.R. Writes only passed or failed to test/RESULT.txt.
suppressPackageStartupMessages(library(haven))
tmp <- tempfile("test_"); dir.create(tmp)
res <- character()
say <- function(name, ok) res <<- c(res, paste0(if (isTRUE(ok)) "passed" else "failed", "  ", name))

# A file with planted weighted shares. Each cell has its number of people, and its weights add up to the planted share.
# Weights vary inside a cell, and the counts do not follow the shares, so an unweighted share is wrong.
cell <- function(n, share, ...) { w <- rep(c(0.5, 1, 1.5), length.out = n); data.frame(..., W = w / sum(w) * share) }
make <- function(yes1, no1, suffix = "_W164") {
  na1 <- 0.2; nogpt1 <- 0.2; none1 <- 100 - yes1 - no1 - na1 - nogpt1
  f1 <- rbind(cell(1100, yes1 * 0.4, G1 = 1, U = 1, AGE = 1, E = 1), cell(300, yes1 * 0.6, G1 = 2, U = 1, AGE = 3, E = 5),
              cell(700, no1, G1 = 2, U = 2, AGE = 2, E = 1), cell(20, na1, G1 = 1, U = 99, AGE = 2, E = 2),
              cell(412, none1, G1 = 3, U = NA, AGE = 4, E = 5), cell(10, nogpt1, G1 = 99, U = NA, AGE = 4, E = 5))
  f1$FORM <- 1; f1$A <- NA; f1$B <- NA; f1$C <- NA
  f2 <- rbind(cell(1500, 60, G1 = 1, A = 1, B = 2, C = 1, AGE = 2, E = 1), cell(500, 15, G1 = 2, A = 2, B = 1, C = NA, AGE = 3, E = 5),
              cell(530, 24, G1 = 3, A = NA, B = NA, C = NA, AGE = 4, E = 5), cell(51, 1, G1 = 3, A = NA, B = NA, C = NA, AGE = 4, E = 2))
  f2$FORM <- 2; f2$U <- NA
  x <- rbind(f1, f2[names(f1)])
  x$W <- x$W / mean(x$W)
  yn <- c("Yes" = 1, "No" = 2, "Refused" = 99)
  spss <- function(z, l) labelled_spss(as.numeric(z), l, na_values = 99)
  d <- data.frame(QKEY = seq_len(nrow(x)))
  d$FORM <- labelled(x$FORM, c("Form 1" = 1, "Form 2" = 2))
  d$EMPLSIT <- spss(x$E, c("Full time" = 1, "Part time" = 2, "Retired" = 5, "Refused" = 99))
  d$GPT1 <- spss(x$G1, c("A lot" = 1, "A little" = 2, "Nothing at all" = 3, "Refused" = 99))
  d$GPTUSE <- spss(x$U, yn); d$GPT2_a <- spss(x$A, yn); d$GPT2_b <- spss(x$B, yn); d$GPT2_c <- spss(x$C, yn)
  d$WEIGHT <- x$W
  names(d)[-1] <- paste0(names(d)[-1], suffix)
  d$F_AGECAT <- labelled(as.numeric(x$AGE), c("18-29" = 1, "30-49" = 2, "50-64" = 3, "65+" = 4))
  d
}
run <- function(d, name, args = character(), zip = FALSE) {
  f <- file.path(tmp, paste0(name, "-MADE-UP.sav")); write_sav(d, f)
  if (zip) { z <- sub("sav$", "zip", f); old <- setwd(tmp); utils::zip(z, basename(f), flags = "-q"); setwd(old); f <- z }
  o <- file.path(tmp, paste0("out-", name))
  log <- suppressWarnings(system2("Rscript", c("code/share.R", shQuote(f), shQuote(o), args), stdout = TRUE, stderr = TRUE))
  list(ok = is.null(attr(log, "status")), log = paste(log, collapse = " "),
       t = if (file.exists(file.path(o, "table.tsv"))) read.delim(file.path(o, "table.tsv")),
       c = if (file.exists(file.path(o, "checks.txt"))) readLines(file.path(o, "checks.txt")))
}
val <- function(r, item, row, what = "computed") r$t[r$t$item == item & r$t$row == row, what]

a <- run(make(61, 11), "planted")
say("the script finishes on a .sav file", a$ok)
say("the planted share of Form 1 comes back", abs(val(a, "GPTUSE", "yes") - 61) < 1e-6)
say("the five rows of GPTUSE add up to 100", abs(sum(a$t$computed[a$t$item == "GPTUSE"]) - 100) < 1e-6)
say("the no answer code is kept apart from not asked", abs(val(a, "GPTUSE", "no answer") - 0.2) < 1e-6)
say("the unweighted share differs from the planted one", abs(val(a, "GPTUSE", "yes", "unweighted") - 61) > 1)
say("the base is all of Form 1", val(a, "GPTUSE", "yes", "n") == 2542)
say("the planted shares of Form 2 come back", abs(val(a, "GPT2a", "yes") - 60) < 1e-6 && abs(val(a, "GPT2b", "yes") - 15) < 1e-6)
say("the share of workers uses workers only", abs(val(a, "GPT2c, workers", "yes") - 100 * 60 / 61) < 1e-6)
say("a share far from the printed one gives MISS", grepl("verdict: MISS", a$log))
say("the output of a made-up file says so", any(grepl("MADE UP", a$c)))
b <- run(make(34.2, 45.8), "near", zip = TRUE)
say("the script finishes on a zip, and a share that rounds to the printed one gives MATCH", b$ok && grepl("verdict: MATCH", b$log))
g <- run(make(35.2, 44.8), "band")
say("a share in the 4 percent band with another rounding gives ASK", g$ok && grepl("ASK", g$log))
h <- run(make(61, 11, suffix = ""), "nosuffix")
say("names without the wave's suffix are found", h$ok)
stops <- function(d, name, word) { r <- run(d, name); !r$ok && grepl(word, r$log) }
x <- make(61, 11); names(x)[names(x) == "WEIGHT_W164"] <- "WEIGHT_OTHER"
say("an unknown weight name stops the script and lists the columns", stops(x, "noweight", "WEIGHT_OTHER"))
say("the weight can then be named by hand", { r <- run(x, "named", "weight=WEIGHT_OTHER"); r$ok && abs(val(r, "GPTUSE", "yes") - 61) < 1e-6 })
x <- make(61, 11); x$EMPLSIT_W164 <- NULL; r <- run(x, "noside")
say("a missing side column skips its check and says so", r$ok && any(grepl("skipped.*emplsit", r$c)) && abs(val(r, "GPTUSE", "yes") - 61) < 1e-6)
x <- make(61, 11); x$GPTUSE_W164 <- NULL
say("a missing main column stops the script", stops(x, "nomain", "GPTUSE: 0 matches"))
x <- make(61, 11); x$GPTUSE_W164 <- labelled_spss(as.numeric(x$GPTUSE_W164), c("No" = 1, "Yes" = 2, "Refused" = 99), na_values = 99)
say("reversed codes stop the script", stops(x, "reversed", "is labelled"))
x <- make(61, 11); x$FORM_W164[1] <- 2
say("a broken route stops the script", stops(x, "route", "not routed"))
writeLines(c("MADE UP, FOR EXECUTION ONLY: tests of code/share.R", res, sprintf("%d of %d passed", sum(grepl("^passed", res)), length(res))), "test/RESULT.txt")
cat(readLines("test/RESULT.txt"), sep = "\n")
