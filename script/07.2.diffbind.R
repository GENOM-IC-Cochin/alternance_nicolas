library(Diffbind)
library(stringr)
library(parallel)
library(R2HTML)
library(tidyr)
source('epipipe_module.R')
setwd("/datas/PROJETS/2020/NGS20-001-chip3/BAM")
dir.create('ChIPQC')

# get the bamfiles
bamfiles = list.files(getwd(),full.names=FALSE, pattern="^.*bam$")
# function that takes a bam filepath and gives the bed filepath
get_bedpath = function(bam){
  Peaks = paste0("../BED/",str_extract(bam, ".*(?=\\.bam$)"),".bed") # bed are in ../BED/*.bed
  return(Peaks)
}
## Make the samplesheet
samplesheet = data.frame('bamReads'=bamfiles)%>%
  tidyr::separate(bamReads, into = c("Tissue", "Condition", "Method", "Replicate"), 
                  sep = "_", remove = F)%>%
  filter(str_detect(bamReads, 'Input', negate = T))%>%
  mutate(Peaks = get_bedpath(bamfiles), # build the bedfiles
         ControlID = str_replace(bamReads, Tissue, 'Input'))%>% # build the Input file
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
                             contrast = c('Condition','AJ','EF10'))
  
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
  HTML(anno, file = paste0("diffbind/report",comment,"html"))

  png(paste0("diffbind/PCA",comment,".png"), width = 720, height = 720)
  dba.plotPCA(db_analysis, label = DBA_ID, method=DBA_DESEQ2)
  dev.off()
  
  png(paste0("diffbind/heatmap",comment,".png"), width = 720, height = 720)
  dba.plotHeatmap(db_analysis, method=DBA_DESEQ2)
  dev.off()
  
  print("done")
}

print("JOB DONE")
