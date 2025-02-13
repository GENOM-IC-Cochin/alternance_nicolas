library(ATACseqQC)
library(parallel)
# library(doParallel)
library(R2HTML)
library(stringr)

codeforparallel = function(bamfile){
  library(ATACseqQC)
  return(bamQC(bamfile = bamfile, index = paste0(bamfile,".bai"),outPath = NULL))
  # HTML(res, str_replace(bamfile, ".cleaned.bam", "bam.html"))
}

setwd("/datas/PROJETS/2020/NGS20-001-chip3/BAM")
nThreads <- 6
# clusterOfThreads <- makeCluster(nThreads, type = "FORK")
# registerDoParallel(clusterOfThreads, cores = nThreads)
# clusterExport(clusterOfThreads, "variable", envir = .GlobalEnv) #export variables to be used by parLapply

bamFiles <- list.files(getwd(), full.names = TRUE, pattern = "\\.bam$")
print(bamFiles)
QCout <- mclapply(bamFiles, codeforparallel, mc.cores = nThreads)
save(QCout, file = "bamQCout.Rdata")

getstatsfromQC <- function(QC){
  return(c("NRF"=QC$nonRedundantFraction, "PBC1"=QC$PCRbottleneckCoefficient_1, "PBC2"=QC$PCRbottleneckCoefficient_2))
}
QClist = lapply(QCout, getstatsfromQC)
bamID <- str_extract(string = bamFiles, pattern = '(?<=BAM/).*(?=\\.bam)')
names(QClist) <- bamID
QCdf = t(as.data.frame(QClist))

capture.output(QCdf, file = "bamQCout.csv")
HTML(QCdf, "bamQC.html", append = FALSE)
save(QCdf, file='bamQC.Rdata')

print("JOB DONE bamQC")
