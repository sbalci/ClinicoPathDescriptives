# Read-only. Run with Rscript --vanilla histopathology-origin.R /path/to/ClinicoPathDescriptives
# Local committed samples, binary workbook, and normalized R data. No individual values printed.
args <- commandArgs(TRUE)
repo <- normalizePath(if (length(args)) args[1L] else ".")
path <- file.path(repo, "data")
book <- "histopathologyDescriptives.omv"
git_read <- function(ref, file) {
    cmd <- paste("git -C", shQuote(repo), "show", shQuote(paste0(ref, ":", file)))
    con <- pipe(cmd, "rb")
    on.exit(close(con))
    readBin(con, "raw", 1e7)
}
initial <- "92eecda6d16b523eaba60e6e76a2da6520be28c9"
archived <- git_read(initial, "data/histopathology.rda")
rda <- file.path(path, "histopathology.rda")
read_data <- function(file) {
    e <- new.env(parent = emptyenv())
    invisible(load(file, envir = e))
    as.data.frame(e$histopathology)
}
old <- local({
    con <- rawConnection(memDecompress(archived, "bzip2"))
    on.exit(close(con))
    read_data(con)
})
ref <- read_data(rda)
stopifnot(identical(names(old), names(ref)), nrow(old) == nrow(ref))
orig_match <- vapply(names(ref), function(n) identical(old[[n]], ref[[n]]), logical(1))
cat("Initial 2020-07-04 sibling RDA columns exactly equal to current RDA:",
    sum(orig_match), "of", ncol(ref), "\n")
stopifnot(all(orig_match))
doc <- strsplit(rawToChar(git_read(initial, "R/data.R")), "\n", fixed = TRUE)[[1]]
cat("Initial sibling description", paste0(initial, ":R/data.R:29"), doc[29], "\n")
omv <- jmvReadWrite::read_omv(file.path(path, book), sveAtt = FALSE)
cat("jmvReadWrite", as.character(utils::packageVersion("jmvReadWrite")),
    "OMV", dim(omv), "RDA", dim(ref), "\n")
stopifnot(nrow(ref)==250L, ncol(ref)==38L, identical(names(omv), c(names(ref), "Death_duplicate")))
# jamovi adds the warning only to the duplicate. Compare the same data and missing codes.
stopifnot(startsWith(attr(omv$Death_duplicate, "jmv-desc"), "Duplicate of Death"))
attr(omv$Death_duplicate, "jmv-desc") <- NULL
cat("Death_duplicate vs Death, exact including missing:", identical(omv$Death_duplicate, omv$Death),
    "sex strata with >1 nonmissing Death_duplicate value:",
    sum(rowSums(table(omv$Sex, omv$Death_duplicate)>0)>1), "\n")
stopifnot(identical(omv$Death_duplicate, omv$Death))
decode <- function(x, source, destination) {
    stopifnot(all(is.na(x) | x %in% source))
    destination[match(x, source)]
}
for (nm in names(omv)) if (is.factor(omv[[nm]])) omv[[nm]] <- as.character(omv[[nm]])
for (nm in c("Name","SurgeryDate")) {
    stopifnot(sum(omv[[nm]]=="", na.rm=TRUE)==1L)
    omv[[nm]][omv[[nm]] == ""] <- NA_character_
}
booleans <- c("YANLI\u015e", "DO\u011eRU")
for (nm in c("Death", "Valid"))
    omv[[nm]] <- decode(omv[[nm]], c(FALSE,TRUE), booleans)
omv$Smoker <- decode(omv$Smoker, c("NonSmoker","Smoker"), booleans)
for (nm in c("Rater 1", "Rater 2", "Rater 3", "New Test", "Golden Standart"))
    omv[[nm]] <- decode(omv[[nm]], c("Negative","Positive"), 0:1)
for (nm in c("Rater A","Rater B"))
    omv[[nm]] <- decode(omv[[nm]], c("Mild", "Moderate", "Severe"), 1:3)
for (nm in c("Grade","TStage","Anti-X-intensity","Anti-Y-intensity"))
    omv[[nm]] <- as.numeric(omv[[nm]])
err <- unlist(lapply(names(ref), function(nm) {
    x <- ref[[nm]]
    y <- omv[[nm]]
    stopifnot(identical(is.na(x), is.na(y)))
    if (is.numeric(x)) {
        stopifnot(is.numeric(y))
        delta <- abs(x - y)
        delta[is.na(x)] <- 0
        if (any(delta>0))
            cat(nm, "nonzero numeric differences", sum(delta>0), "max", max(delta), "\n")
        delta
    } else {
        stopifnot(identical(as.character(x),as.character(y)))
        rep(0,length(x))
    }
}))
cat("Normalized row-order matches including",sum(is.na(ref)), "missing cells:",
    sum(err == 0), "exact and", sum(err <= .Machine$double.eps), "within machine epsilon of",
    length(err), "\n")
stopifnot(all(err <= .Machine$double.eps))
