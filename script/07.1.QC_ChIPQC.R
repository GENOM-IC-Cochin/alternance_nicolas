library(ChIPQC)
library(stringr)
library(parallel)
library(R2HTML)
library(tidyr)
setwd("/datas/PROJETS/2020/NGS20-001-chip3/BAM") # where the bamfiles are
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

print("making the report")
chipObj = ChIPQC(experiment = samplesheet)
print(chipObj)
save(chipObj, file = 'ChIPQC/chipObj.Rdata')

print("writing the report")
report = ChIPQCreport(chipObj, reportName='ChIPQCreport', reportFolder = 'ChIPQC')
save(chipreport, file = 'ChIPQC/chipreport.Rdata')

print("JOB DONE ChIPQC")

