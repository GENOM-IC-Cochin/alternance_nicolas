library(DiffBind, quietly = TRUE, warn.conflicts = FALSE, verbose = FALSE)
library(stringr, quietly = TRUE, warn.conflicts = FALSE, verbose = FALSE)
library(R2HTML, quietly = TRUE, warn.conflicts = FALSE, verbose = FALSE)
library(stringr)
source('~/projects/NGS20-001-chip3/script/compare_module.R')
setwd("/datas/PROJETS/2020/NGS20-001-chip3/BAM")

## samplesheet =====================================
bamfiles = list.files(getwd(),full.names=FALSE, pattern="^.*bam$")
bamfiles = str_subset(bamfiles, pattern = "Input", negate = T) # remove the input
lbamfiles = strsplit(str_extract(bamfiles, ".*(?=bam)"), "_")
id_mark <- unlist(lapply(lbamfiles, '[[', 1), use.names=F) ## H3K4me3, H3K9me3, H4K20me3, ...
id_cond <- unlist(lapply(lbamfiles, '[[', 2), use.names=F) ## AJ or EF10
id_method <- unlist(lapply(lbamfiles, '[[', 3), use.names=F) ## chip, AM, H
id_rep <- unlist(lapply(lbamfiles, '[[', 4), use.names=F) ## AJ or EF10
id_ID <- unlist(lapply(lbamfiles, '[[', 5), use.names=F) ## K09422002
sample_id <- paste(id_mark, id_cond, id_method, id_rep, id_ID, sep = "_")
bedfiles = unlist(lapply(bamfiles, FUN=function(bam){
  Peaks = paste0("../BED/",str_extract(bam, ".*(?=\\.bam$)"),".bed")
  return(Peaks)}))
bedverif <- unlist(lapply(bedfiles, file.exists))
print('bedfiles that are not found by R :')
print(bedfiles[!bedverif])

samples = data.frame("SampleIDs" = sample_id,
                     # "ControlID" = ControlIDlist,
                     "Replicate" = id_rep,
                     "Method" = id_method,
                     "bamReads" = bamfiles,
                     # "bamControl" = bamControllist,
                     "Peaks" = bedfiles,
                     "PeakCaller" = "narrow",
                     "Condition" = id_cond,
                     "Tissue" = id_mark)

print(samples)
write.csv(samples, file ="diffbind/samples.csv")

## function =====================================

diffbind_analysis <- function(mark, samples, comment=''){
  
  samples <- samples%>%
    dplyr::filter(Tissue==mark)%>%
    dplyr:: filter(str_detect(Condition, 'AJ|EF10'))%>%
    dplyr::filter(Method!='AM')
  print(samples)
  
  dbObj = dba(sampleSheet = samples)
  print(dbObj$config$RunParallel)
  print('count')
  db_count = dba.count(dbObj, summits=FALSE)
  save(db_count, file = paste0("diffbind/",mark, comment, "_count.Rdata"))
  print(paste0("diffbind/",mark, comment, "_count.Rdata"))
  
  print('normalization')
  db_norm = dba.normalize(db_count)
  db_norm$samples$Treatment = db_norm$samples$Method
  
  print('contrast')
  db_contrast = dba.contrast(db_norm, 
                             # design = "~Condition + Treatment",
                             contrast = c('Condition','AJ','EF10'))
  
  print("analysis")
  print(mark)
  db_analysis = dba.analyze(db_contrast, bBlacklist = FALSE, 
                                  bGreylist = FALSE)
  save(db_analysis, file = paste0("diffbind/",mark, comment, "_analysis.Rdata"))
  
  print("report")
  print(mark)
  db_report = dba.report(db_analysis, DataType = DBA_DATA_FRAME)
  save(db_report, file = paste0("diffbind/", mark, comment, "_report.Rdata"))

  # print("html report export")
  # print(mark)
  # HTML(as.data.frame(db_report), file = paste0("diffbind/", mark,"_report.html"))

  print("bed report export")
  print(mark)
  export.bed(GRanges(db_report), paste0("diffbind/", mark, comment, "_report.bed"))
  
  print("annotation")
  print(mark)
  anno = add_anno(db_report)
  print('save')
  save(anno, file = paste0("diffbind/", mark, comment, "_anno.Rdata"))
  print('write')
  write.table(anno, paste0("diffbind/", mark, comment, "_anno.dat"))

  png(paste0("diffbind/",mark, comment, "_PCA.png"), width = 720, height = 720)
  dba.plotPCA(db_analysis, label = DBA_ID, method=DBA_DESEQ2)
  dev.off()
  
  png(paste0("diffbind/",mark, comment, "_heatmap.png"), width = 720, height = 720)
  dba.plotHeatmap(db_analysis, method=DBA_DESEQ2)
  dev.off()
  
  print("done")
  print(mark)
}

# diffbind_analysis('H4K20me3',samples, '_all')
# diffbind_analysis('H4K20me3',
#                   samples%>%
#                     dplyr::filter(!SampleIDs %in% c('H4K20me3_AJ_chip_Rep1_.', 
#                                                     'H4K20me3_AJ_chip_Rep2_.')),
#                   '_nochip')
# load('diffbind/H4K20me3_nochip_count.Rdata')
# dba.plotHeatmap(db_count)
##  batch effect too strong

diffbind_analysis('H4K20me3',
                  samples%>%
                    dplyr::filter(!SampleIDs %in% c('H4K20me3_EF10_H_Rep1_C15410207-S4-crun1.', 'H4K20me3_AJ_chip_Rep3_.')), 
                  '_noHchip')
# load('diffbind/H4K20me3_noHchip_count.Rdata')
# dba.plotHeatmap(db_count)

# diffbind_analysis('H3K9me3', samples, '_all')

png(paste0("diffbind/",mark, comment, "_PCA0.png"), width = 720, height = 720)
dba.plotPCA(dbObj, label = DBA_ID)
dev.off()

png(paste0("diffbind/",mark, comment, "_heatmap0.png"), width = 720, height = 720)
dba.plotHeatmap(dbObj)
dev.off()

print("JOB DONE")
