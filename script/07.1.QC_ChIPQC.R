library(ChIPQC)
library(stringr)
library(BiocParallel)
library(R2HTML)
register(MulticoreParam(workers = 6))
setwd("/datas/PROJETS/2020/NGS20-001-chip3/BAM")
print("start ChIPQC")

bamfiles = list.files(getwd(),full.names=FALSE, pattern="^.*bam$")
bamfiles = str_subset(bamfiles, pattern = "Input", negate = T) # remove the input
lbamfiles = strsplit(bamfiles, "_")
id_mark <- unlist(lapply(lbamfiles, '[[', 1), use.names=F) ## H3K4me3, H3K9me3, H4K20me3, ...
id_cond <- unlist(lapply(lbamfiles, '[[', 2), use.names=F) ## AJ or EF10
id_method <- unlist(lapply(lbamfiles, '[[', 3), use.names=F) ## chip, AM, H
# id_rep <- unlist(lapply(lbamfiles, '[[', 4), use.names=F) ## AJ or EF10
id_rep = unlist(str_extract(bamfiles, "(?<=rep)\\d"), use.names=F)
sample_id <- paste(id_mark, id_cond, id_method, id_rep, sep = "_")
bedfiles = unlist(lapply(bamfiles, FUN=function(bam){
  Peaks = paste0("../BED/",str_extract(bam, ".*(?=\\.bam$)"),".bed")
  return(Peaks)}))
bedverif <- unlist(lapply(bedfiles, file.exists))
print('bedfiles in list but not in directory :')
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

print("making the report")
chipObj = ChIPQC(experiment = samples)
print(chipObj)
save(chipObj, file = 'diffbind/chipObj.Rdata')

print("writing the report")
dir.create('ChIPQC')
report = ChIPQCreport(chipObj, reportName='ChIPQCreport', reportFolder = 'ChIPQC')
save(chipreport, file = 'diffbind/chipreport.Rdata')

print("JOB DONE ChIPQC")

