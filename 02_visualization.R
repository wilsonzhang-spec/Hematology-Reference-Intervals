plot_results <- function(s, out) {
  a <- subset(s,scenario=='all_remaining')
  png(file.path(out,'reference_intervals.png'),width=1600,height=1400,res=150)
  par(mfrow=c(5,2),mar=c(3,4,3,1))
  for(m in unique(a$marker)) {
    z <- a[a$marker==m,]; lim <- range(c(z$lower_CI90_low,z$upper_CI90_high)); if(diff(lim)==0) lim<-lim+c(-.5,.5)
    plot(z$GENDER,z$lower,type='n',ylim=lim,xaxt='n',xlab='',ylab='Value',main=gsub('_',' ',m),cex.main=.85)
    axis(1,at=0:1,labels=c('Group 0','Group 1')); segments(z$GENDER,z$lower,z$GENDER,z$upper,lwd=4,col='steelblue'); points(z$GENDER,z$lower,pch=19); points(z$GENDER,z$upper,pch=19)
    segments(z$GENDER-.07,z$lower_CI90_low,z$GENDER-.07,z$lower_CI90_high,lwd=2); segments(z$GENDER+.07,z$upper_CI90_low,z$GENDER+.07,z$upper_CI90_high,lwd=2)
  }; dev.off()
  png(file.path(out,'verification_coverage.png'),width=1500,height=1000,res=150)
  par(mar=c(5,15,3,1)); labels<-paste(a$marker,a$GENDER); barplot(rev(100-a$outside_pct),names.arg=rev(labels),horiz=TRUE,las=1,xlim=c(0,100),cex.names=.65,col='steelblue',xlab='Inside interval (%)'); abline(v=90,lty=2); dev.off()
}
