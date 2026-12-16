# Rainfall windows for stormwater sampling at Perth Airport

I used daily rainfall at Perth Airport to compare three-month standby rosters. I selected July–September using 1991–2020 rainfall, then tested the same months against 2021–2025. They captured 19 of 36 qualifying days in the later period. At a drain, a sampling decision would also depend on rainfall timing, flow and safe access.

[Illustrated report](index.html) · [Window comparison](results/window_comparison.csv)

Run `source("analysis.R")` in base R from the project root to reproduce the four result tables. Run `rmarkdown::render("report.Rmd", output_file="index.html")` to rebuild the report. The bundled NOAA GHCN-Daily subset includes December 1990 for the antecedent rainfall checks and observations through December 2025. The optional collection script downloads the station archive and replaces the local subset when run.

[NOAA station archive, ASN00009021](https://www.ncei.noaa.gov/pub/data/ghcn/daily/all/ASN00009021.dly)

[Read the report](https://acaitx00-coder.github.io/Perth-Rainfall/)
