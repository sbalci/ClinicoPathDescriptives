# Run after validate-gui-examples.R with the same temporary CPD_REPLAY_DIR.
# The extracted module and its dependency libraries must be on the R search path.
lib <- normalizePath(Sys.getenv("CPD_LIB"), mustWork = TRUE)
path <- Sys.getenv("CPD_REPLAY_DIR")
stopifnot(nzchar(path), dir.exists(path))
library(ClinicoPathDescriptives, lib.loc = lib)
stopifnot(identical(normalizePath(find.package("ClinicoPathDescriptives")),
                    file.path(lib, "ClinicoPathDescriptives")))
options(sass.cache = FALSE, device = function(...) grDevices::pdf(NULL))
for (analysis in c("crosstable", "dataquality")) {
  saved <- readRDS(file.path(path, paste0(analysis, ".rds")))
  fun <- getExportedValue("ClinicoPathDescriptives", analysis)
  args <- saved$options[intersect(names(saved$options), names(formals(fun)))]
  args$vars <- unlist(args$vars, use.names = FALSE)
  args$data <- saved$data
  if (analysis == "dataquality" && is.logical(args$data$smoking_history_logical)) {
    # jmvReadWrite returns logicals here. The jamovi engine supplies a nominal variable.
    args$data$smoking_history_logical <- factor(args$data$smoking_history_logical)
  }
  result <- do.call(fun, args)
  live <- as.character(result[[saved$panel]]$content)
  stopifnot(nzchar(live), identical(live, saved$html))
  cat("PASS", analysis, saved$panel, nchar(live), "characters\n")
}
