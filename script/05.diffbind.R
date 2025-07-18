library(Diffbind)
library(stringr)
library(parallel)
library(R2HTML)
library(tidyr)
source('./script/epipipe_module.R') ## for addanno function
setwd("./BAM")
dir.create('ChIPQC')

# get the bamfiles
bamfiles = list.files(getwd(),full.names=FALSE, pattern="^.*bam$")
# function that takes a bam filepath and gives the bed filepath
get_bedpath = function(bam){
  narrowsignature = 'H3K4me3'
  Peaks = paste0("../BED/",str_extract(bam, ".*(?=\\.bam$)"),
                 if_else(str_detect(bam, narrowsignature),"_peaks.narrowPeak","_peaks.broadPeak"))
  return(Peaks)
}
## Make the samplesheet
samplesheet = data.frame('bamReads'=bamfiles)%>%
  tidyr::separate(bamReads, into = c("Factor", "Tissue", "Replicate"), 
                  sep = "_", remove = F)%>%
  filter(str_detect(bamReads, 'Input', negate = T))%>%
  mutate(Condition = ifelse(Tissue=='cond_to_test', 'MUT','WT'))%>%
  mutate(SampleID = str_extract(bamReads, ".*(?=\\.bam$)"))%>%
  mutate(Replicate = str_extract(Replicate, '(?<=Rep)\\d+'))%>%
  mutate(PeakCaller = 'narrowPeak')%>%
  mutate(Peaks = get_bedpath(bamReads), # build the bedfiles
         ControlID = str_replace(bamReads, Factor, 'Input'))%>% # build the Input file
  mutate(ControlID = if_else(file.exists(ControlID), ControlID, NA),  # remove the inputs that don't exists (CUT&Tag, CUT&RUN don't need inputs)
         Peaks = if_else(file.exists(Peaks), Peaks, NA)) # remove the beds that don't exist

## function =====================================

diffbind_analysis <- function(samples, comment=''){
  
  dbObj = dba(sampleSheet = samples)
  print(dbObj$config$RunParallel)
  print('count')
  db_count = dba.count(dbObj, summits=FALSE)
  save(db_count, file = paste0("diffbind/count",comment,".Rdata"))
  print(paste0("diffbind/count",comment,".Rdata"))
  
  print('normalization')
  db_norm = dba.normalize(db_count)
  db_norm$samples$Treatment = db_norm$samples$Method
  
  print('contrast')
  db_contrast = dba.contrast(db_norm, 
                             contrast = c('Condition','WT','KO'))
  
  print("analysis")
  
  db_analysis = dba.analyze(db_contrast, bBlacklist = FALSE, 
                                  bGreylist = FALSE)
  save(db_analysis, file = paste0("diffbind/analysis",comment,".Rdata"))
  
  print("report")
  
  db_report = dba.report(db_analysis, DataType = DBA_DATA_FRAME)
  save(db_report, file = paste0("diffbind/report",comment,".Rdata"))
  HTML(as.data.frame(db_report), file = paste0("diffbind/report",comment,".html"), append=FALSE)

  print("bed report export")
  rtracklayer::export(GRanges(db_report), paste0("diffbind/report",comment,".bed"))
  
  print("annotation")
  anno = add_anno(db_report)

  print('save')
  save(anno, file = paste0("diffbind/anno",comment,".Rdata"))

  print('write')
  write.table(anno, paste0("diffbind/anno",comment,".dat"))

  print('HTML')
  HTML(anno, file = paste0("diffbind/report",comment,".html"))

  png(paste0("diffbind/PCA",comment,".png"), width = 720, height = 720)
  dba.plotPCA(db_analysis, label = DBA_ID)
  dev.off()
  
  png(paste0("diffbind/heatmap",comment,".png"), width = 720, height = 720)
  dba.plotHeatmap(db_analysis)
  dev.off()
  
  print("done")
}

print("JOB DONE")
