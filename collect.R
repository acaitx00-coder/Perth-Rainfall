# Regenerate a snapshot on demand. An optional argument supplies a local station file.
args <- commandArgs(trailingOnly=TRUE)
url <- "https://www.ncei.noaa.gov/pub/data/ghcn/daily/all/ASN00009021.dly"
input <- if (length(args)) args[1] else tempfile()
if (!length(args)) download.file(url,input,mode="wb")
lines <- readLines(input,warn=FALSE)
key <- substr(lines,12,17)
keep <- substr(lines,1,11)=="ASN00009021" & substr(lines,18,21)=="PRCP" &
        key >= "199012" & key <= "202512"
raw <- lines[keep]
stopifnot(length(raw)==421, !anyDuplicated(key[keep]), all(nchar(raw)==269))
dir.create("data",showWarnings=FALSE)
writeLines(raw,"data/perth_prcp.dly",useBytes=TRUE)

