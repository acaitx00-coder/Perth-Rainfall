# Parse the archived GHCN daily precipitation records and compare staffing windows.
raw <- readLines("data/perth_prcp.dly")
dates <- seq(as.Date("1990-12-01"),as.Date("2025-12-31"),by="day")
key <- substr(raw,12,17)
stopifnot(all(substr(raw,1,11)=="ASN00009021"), all(substr(raw,18,21)=="PRCP"),
          !anyDuplicated(key), all(nchar(raw)==269))
row <- match(format(dates,"%Y%m"),key)
start <- 22L + 8L*(as.integer(format(dates,"%d"))-1L)
value <- as.integer(substring(raw[row],start,start+4L))
measurement <- trimws(substring(raw[row],start+5L,start+5L))
quality <- trimws(substring(raw[row],start+6L,start+6L))
source_flag <- trimws(substring(raw[row],start+7L,start+7L))
good <- !is.na(value) & value>=0 & quality=="" & measurement %in% c("","T")
rain <- ifelse(good,value/10,NA_real_)
lag_days <- function(x,k) c(rep(NA_real_,k),head(x,-k))
dry3 <- lag_days(rain,1)<1 & lag_days(rain,2)<1 & lag_days(rain,3)<1
daily <- data.frame(date=dates,rain_mm=rain,measurement,quality,source_flag,dry3)
daily <- subset(daily,date>=as.Date("1991-01-01"))
daily$year <- as.integer(format(daily$date,"%Y"))
daily$month <- as.integer(format(daily$date,"%m"))
daily$period <- ifelse(daily$year<=2020,"Baseline","Holdout")
# Missing days require revisiting denominators before comparing periods.
stopifnot(!anyNA(daily$rain_mm), !anyNA(daily$dry3), !anyDuplicated(daily$date))
base <- subset(daily,period=="Baseline")
test <- subset(daily,period=="Holdout")
months_in <- function(start) ((start-1L + 0:2) %% 12L)+1L
window_name <- function(start) paste(month.abb[months_in(start)[c(1,3)]],collapse=" to ")
screen <- function(d,threshold,after_dry) {
  d$rain_mm>=threshold & (!after_dry | d$dry3)
}
compare_windows <- function(d,threshold,after_dry) {
  eligible <- screen(d,threshold,after_dry)
  counts <- sapply(1:12,function(m) sum(eligible & d$month %in% months_in(m)))
  data.frame(start=1:12,window=sapply(1:12,window_name),days=counts,
             total=sum(eligible),share=100*counts/sum(eligible))
}
thresholds <- c(5,10,20)
design <- expand.grid(threshold=thresholds,after_dry=c(FALSE,TRUE))
evaluation <- do.call(rbind,lapply(seq_len(nrow(design)),function(i){
  t <- design$threshold[i]
  dry <- design$after_dry[i]
  train <- compare_windows(base,t,dry)
  validation <- compare_windows(test,t,dry)
  # Resolve ties by earliest numerical start month and report the tie count.
  best <- which.max(train$days)
  data.frame(threshold=t,after_dry=dry,start=best,window=train$window[best],
    ties=sum(train$days==max(train$days)),base_hits=train$days[best],
    base_total=train$total[best],base_pct=train$share[best],
    test_hits=validation$days[best],test_total=validation$total[best],
    test_pct=validation$share[best])
}))
primary <- subset(evaluation,threshold==10 & after_dry)
annual <- do.call(rbind,lapply(split(daily,daily$year),function(d){
  flag <- screen(d,10,TRUE)
  n <- sum(flag)
  caught <- sum(flag & d$month %in% months_in(primary$start))
  data.frame(year=d$year[1],eligible=n,captured=caught,share=if(n) 100*caught/n else NA_real_)
}))
monthly <- do.call(rbind,lapply(split(daily,list(daily$period,daily$month)),function(d)
  data.frame(period=d$period[1],month=d$month[1],days=nrow(d),
             rain10=sum(d$rain_mm>=10),after_dry=sum(screen(d,10,TRUE)))))
stopifnot(sum(annual$captured)==primary$base_hits+primary$test_hits,
          sum(monthly$after_dry)==sum(annual$eligible))
dir.create("results",showWarnings=FALSE)
write.csv(daily,"results/daily.csv",row.names=FALSE)
write.csv(evaluation,"results/window_comparison.csv",row.names=FALSE)
write.csv(annual,"results/annual.csv",row.names=FALSE)
write.csv(monthly,"results/monthly.csv",row.names=FALSE)

