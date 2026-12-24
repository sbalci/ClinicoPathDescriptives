# Independent normal EM implementation for Little's statistic.
# Group rows on full observation masks with no integer encoding.
little_base <- function(d, tol = 1e-10, maxsteps = 200L) {
  x <- as.matrix(d)
  n <- nrow(x)
  p <- ncol(x)
  groups <- split(seq_len(n), apply(!is.na(x), 1L, paste, collapse = ""))
  mu <- colMeans(x, na.rm = TRUE)
  sigma <- diag(p)
  for (step in seq_len(maxsteps)) {
    expected <- x
    extra <- matrix(0, p, p)
    for (row in groups) {
      missing <- is.na(x[row[1], ])
      observed <- !missing
      if (!any(missing)) next
      weight <- solve(sigma[observed, observed, drop = FALSE],
                      sigma[observed, missing, drop = FALSE])
      delta <- sweep(x[row, observed, drop = FALSE], 2, mu[observed])
      expected[row, missing] <- sweep(delta %*% weight, 2, mu[missing], "+")
      extra[missing, missing] <- extra[missing, missing] +
        length(row) * (sigma[missing, missing] - sigma[missing, observed, drop = FALSE] %*% weight)
    }
    next_mu <- colMeans(expected)
    next_sigma <- (crossprod(sweep(expected, 2, next_mu)) + extra) / n
    error <- max(abs(next_mu - mu), abs(next_sigma - sigma))
    mu <- next_mu
    sigma <- next_sigma
    if (error < tol) break
  }
  stopifnot(error < tol)
  chi <- 0
  df <- -p
  for (rows in groups) {
    o <- !is.na(x[rows[1], ])
    diff <- colMeans(x[rows, o, drop = FALSE]) - mu[o]
    chi <- chi + length(rows) * drop(crossprod(diff, solve(sigma[o, o, drop = FALSE], diff)))
    df <- df + sum(o)
  }
  c(statistic = chi, df = df, p = pchisq(chi, df, lower.tail = FALSE))
}
make_wide <- function() {
  set.seed(223)
  a <- data.frame(matrix(rnorm(200 * 33), 200))
  a[1:30, 32] <- NA
  a[31:60, 33] <- NA
  a[1:30, 1] <- a[1:30, 1] + .5
  a[31:60, 1] <- a[31:60, 1] - .5
  a
}
