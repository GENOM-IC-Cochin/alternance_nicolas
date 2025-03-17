library(ATACseqQC)
library(parallel)
library(R2HTML)
library(stringr)

codeforparallel = function(bamfile){
  library(ATACseqQC)
  return(bamQC(bamfile = bamfile, index = paste0(bamfile,".bai"),outPath = NULL))
}

setwd("/datas/PROJETS/2020/NGS20-001-chip3/MAP/markdup")
nThreads <- 6

bamFiles <- list.files(getwd(), full.names = FALSE, pattern = "bam$")
print(bamFiles)
QCout <- mclapply(bamFiles, codeforparallel, mc.cores = nThreads)
save(QCout, file = "bamQCout.Rdata")

getstatsfromQC <- function(QC){
  return(c("NRF"=QC$nonRedundantFraction, "PBC1"=QC$PCRbottleneckCoefficient_1, "PBC2"=QC$PCRbottleneckCoefficient_2))
}
QClist = lapply(QCout, getstatsfromQC)
bamID <- str_extract(string = bamFiles, pattern = '.*(?=\\.markdup.bam)')
names(QClist) <- bamID
QCdf = t(as.data.frame(QClist))

capture.output(QCdf, file = "bamQC.csv")
HTML(QCdf, "bamQC.html", append = FALSE)
save(QCdf, file='bamQC.Rdata')

print("JOB DONE bamQC")
