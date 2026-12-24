# Run from the repository root with CPD_LIB pointing at the installed module's R library.
lib <- normalizePath(Sys.getenv("CPD_LIB"), mustWork = TRUE)
.libPaths(c(lib, .libPaths()))
library(ClinicoPathDescriptives, lib.loc = lib)
stopifnot(
  identical(normalizePath(find.package("ClinicoPathDescriptives")),
            file.path(lib, "ClinicoPathDescriptives")),
  as.character(packageVersion("ClinicoPathDescriptives")) ==
    read.dcf("DESCRIPTION", fields = "Version")[1, 1]
)
print(R.version.string)
for (pkg in c("ClinicoPathDescriptives", "jmvcore", "performance", "testthat")) {
  cat(pkg, as.character(packageVersion(pkg)), find.package(pkg), "\n")
}
options(sass.cache = FALSE, device = function(...) pdf(NULL))
filter <- if (!identical(Sys.getenv("CPD_FULL"), "yes")) "^cpd-submission-" else NULL
r <- testthat::test_dir(
  "tests/testthat", filter = filter, package = "ClinicoPathDescriptives",
  load_package = "installed", reporter = "summary", stop_on_failure = FALSE
)
d <- as.data.frame(r)
totals <- colSums(d[c("failed", "skipped", "error", "warning", "passed")])
print(totals)
dest <- Sys.getenv("CPD_RESULTS")
if (nzchar(dest)) {
  write.csv(d[c("file", "test", names(totals))], dest, row.names = FALSE)
}
stopifnot(nrow(d) > 0L, all(totals[1:4] == 0L))
