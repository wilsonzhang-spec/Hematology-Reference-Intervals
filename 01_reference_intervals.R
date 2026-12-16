# Endpoint gap/range rule inherited from the original analysis.
dixon <- function(ids, x) {
  if(length(ids)<3L) return(setNames(numeric(),character()))
  ids <- ids[order(x[ids])]; z <- x[ids]; n <- length(z)
  span <- z[n]-z[1L]
  if(span==0) return(setNames(numeric(),character()))
  r <- setNames(c(z[2]-z[1],z[n]-z[n-1])/span,ids[c(1,n)])
  r[r>=1/3]
}
limits <- function(x) {
  ranks <- floor((length(x)+1)*c(.025,.975)+.5)
  setNames(sort(x)[ranks],c('lower','upper'))
}
analyze <- function(d, marker, g, priority, B=5000L) {
  x <- d[[marker]]
  eligible <- which(d$GENDER==g & d$AGE>=18 & d$AGE<60 & !is.na(x))
  pool <- eligible[order(priority[eligible])]; est <- integer(); removed <- integer()
  audit <- data.frame(ID=d$ID[eligible],marker=marker,GENDER=g,value=x[eligible],role='unallocated',dixon_ratio=NA_real_)
  repeat {
    need <- 120L-length(est)
    if(length(pool)<need) stop('Insufficient establishment records: ',marker,' / ',g)
    take <- head(pool,need); pool <- setdiff(pool,take); est <- c(est,take)
    flag <- dixon(est,x)
    if(!length(flag)) break
    ids <- as.integer(names(flag)); removed <- c(removed,ids)
    audit$dixon_ratio[match(ids,eligible)] <- unname(flag)
    est <- setdiff(est,ids)
  }
  ri <- limits(x[est]); boot <- replicate(B,limits(sample(x[est],120L,replace=TRUE)))
  ci <- apply(boot,1,quantile,probs=c(.05,.95),type=1)
  audit$role[match(est,eligible)] <- 'establishment'
  audit$role[match(removed,eligible)] <- 'establishment_Dixon'
  audit$role[match(pool,eligible)] <- 'verification'
  verify <- pool; ver_removed <- integer()
  repeat {
    flag <- dixon(verify,x); if(!length(flag)) break
    ids <- as.integer(names(flag)); ver_removed <- c(ver_removed,ids)
    audit$dixon_ratio[match(ids,eligible)] <- unname(flag)
    verify <- setdiff(verify,ids)
  }
  audit$verification_Dixon <- audit$ID %in% d$ID[ver_removed]
  stopifnot(length(est)==120L,!length(intersect(est,pool)),length(eligible)==length(est)+length(removed)+length(pool),!any(audit$role=='unallocated'))
  summarize <- function(ids,scenario) {
    n <- length(ids); below <- sum(x[ids]<ri[1]); above <- sum(x[ids]>ri[2]); outside <- below+above
    coverage_ci <- if(n) binom.test(n-outside,n)$conf.int else c(NA,NA)
    data.frame(marker=marker,GENDER=g,scenario=scenario,eligible_n=length(eligible),establishment_n=120L,establishment_Dixon_n=length(removed),lower=ri[1],upper=ri[2],lower_CI90_low=ci[1,1],lower_CI90_high=ci[2,1],upper_CI90_low=ci[1,2],upper_CI90_high=ci[2,2],verification_n=n,verification_Dixon_n=length(pool)-n,below=below,above=above,inside=n-outside,outside=outside,outside_pct=if(n) 100*outside/n else NA_real_,coverage_CI95_low=coverage_ci[1],coverage_CI95_high=coverage_ci[2],status=if(n<20) 'insufficient' else if(10*outside<=n) 'within_10_percent' else 'review',row.names=NULL)
  }
  audit$position <- ifelse(audit$role!='verification',NA,ifelse(audit$value<ri[1],'below',ifelse(audit$value>ri[2],'above','within')))
  freq <- as.data.frame(table(x[est])); names(freq)<-c('value','count'); freq$marker<-marker; freq$GENDER<-g
  list(summary=rbind(summarize(pool,'all_remaining'),summarize(verify,'Dixon_sensitivity')),audit=audit,frequency=freq)
}
