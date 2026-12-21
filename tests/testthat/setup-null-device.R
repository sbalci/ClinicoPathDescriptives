# Plots that a test draws without opening a device go to a null device.
# Without this, every test run rewrites tests/testthat/Rplots.pdf.
options(device = function(...) grDevices::pdf(file = NULL))
