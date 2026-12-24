# Generate just the Data Library block. Run from the module root before prepare().
source_file <- "data-raw/gui-examples.yaml"
catalog <- yaml::read_yaml(source_file)$datasets
paths <- vapply(catalog, `[[`, character(1), "path")
stopifnot(!anyDuplicated(paths), !anyDuplicated(vapply(catalog, `[[`, character(1), "name")),
          all(file.exists(file.path("data", paths))))
manifest <- "jamovi/0000.yaml"
lines <- readLines(manifest, warn = FALSE)
before <- yaml::read_yaml(manifest)
registered <- vapply(before$datasets, `[[`, character(1), "path")
stopifnot(!anyDuplicated(registered), setequal(paths, registered))
start <- grep("^datasets:", lines)
stopifnot(length(start) == 1L)
end <- which(seq_along(lines) > start & grepl("^[[:alpha:]]|^[.]{3}$", lines))[1L]
stopifnot(!is.na(end))
# Preserve one-element tag sequences. The R YAML reader simplifies them to scalars.
block <- readLines(source_file, warn = FALSE)
stopifnot(block[1L] == "datasets:")
updated <- c(lines[seq_len(start - 1L)], block, lines[end:length(lines)])
before$datasets <- catalog
stopifnot(identical(yaml::yaml.load(paste(updated, collapse = "\n")), before))
if (!identical(lines, updated)) writeLines(updated, manifest)
stopifnot(identical(yaml::read_yaml(manifest), before))
message("Verified ", length(paths), " Data Library entries")
