library(ChIPQC)
library(parallel)
library(ChIPseeker, include.only = "covplot")

library(ggplot2)
library(ggrepel, include.only = "geom_label_repel")

library(tidyr)
library(dplyr)
library(stringr)


# setwd("workdir/BAM")
setwd("/datas/PROJETS/2025/NGS25-063/BAM/")
dir.create('ChIPQC')

# get the bamfiles
bamfiles = list.files(getwd(),full.names=FALSE, pattern="^.*bam$")
# function that takes a bam filepath and gives the bed filepath
get_bedpath = function(bam){
  narrowregex = 'H3K4me3'
  Peaks = paste0("../BED/",str_extract(bam, ".*(?=\\.bam$)"),
                 if_else(str_detect(bam, narrowregex),"_peaks.narrowPeak","_peaks.broadPeak"))
  return(Peaks)
}
## Make the samplesheet (factor is the histone)
samplesheet = data.frame('bamReads'=bamfiles)%>%
  tidyr::separate(bamReads, into = c("Factor", "Condition", "Replicate"), 
                  sep = "_", remove = F)%>%
  filter(str_detect(bamReads, 'Input', negate = T))%>%
  mutate(SampleID = str_extract(bamReads, ".*(?=\\.bam$)"))%>% # Unique ID
  mutate(Replicate = str_extract(Replicate, '(?<=Rep)\\d+'))%>% # Replicate number
  mutate(Peaks = get_bedpath(bamReads), # build the bedfiles
         ControlID = str_replace(bamReads, Factor, 'Input'))%>% # build the Input file
  mutate(ControlID = if_else(file.exists(ControlID), ControlID, NA),  # remove the inputs that don't exists (CUT&Tag, CUT&RUN don't need inputs)
         Peaks = if_else(file.exists(Peaks), Peaks, NA)) # remove the beds that don't exist

print(samplesheet)
## run ChIPQC -> get reads, peaks, Frip, SSD, RelCC
print("making the report")
chipObj = ChIPQC(experiment = samplesheet)
print(chipObj)
save(chipObj, file = 'ChIPQC/chipObj.Rdata')

print("writing the report")
chipreport = ChIPQCreport(chipObj, reportName='ChIPQCreport', reportFolder = 'ChIPQC')
save(chipreport, file = 'ChIPQC/chipreport.Rdata')

## Make the covplot
print("covplot")

save_covplot =function(bedpath, dir='ChIPQC'){
  id = str_extract(basename(bedpath), ".*(?=_peaks\\.narrowPeak)")
  ggcov = covplot(bedpath, title=id)
  ggsave(file.path(dir,paste0('covplot_', id, '.png')), ggcov, width = 7, height = 7)
}
mapply(save_covplot, samplesheet$Peaks)

setwd('ChIPQC')
## get the df from ChIPQC, add the RiP (not a fraction)
df_chipqc = cbind(QCmetadata(chipObj), QCmetrics(chipObj))%>%
  as.data.frame()%>%
  mutate(Peaks = as.double(Peaks))%>%
  dplyr::rename("Frip" = "RiP%")%>%
  mutate(RiP = Frip*Reads/100)
write.csv(df_chipqc, 'df_chipqc.csv')


## Plot the peaks, reads, frip, and ReadsinPeaks
ggbarplot_peaks = ggplot(df_chipqc)+
  geom_bar(aes(y = ID, x = Peaks), stat = 'identity')+
  ggtitle('Number of peaks')+
  theme_bw()
ggsave('barplot_nb_peaks.png')
ggbarplot_reads = ggplot(df_chipqc)+
  geom_bar(aes(y = ID, x = Reads), stat = 'identity')+
  ggtitle('Number of reads')+
  theme_bw()
ggsave('barplot_nb_reads.png')
ggbarplot_frip = ggplot(df_chipqc)+
  geom_bar(aes(y = ID, x = Frip), stat = 'identity')+
  ggtitle('FRiP')+
  theme_bw()
ggsave('barplot_frip.png')

## Plot the number of reads with the proportion that are in peaks
print("number of reads with the proportion that are in peaks")
df_chipbar = df_chipqc%>%
  select(ID, Reads, RiP, Frip)%>%
  mutate(ReadsoutofPeaks = Reads-RiP)%>%
  dplyr::rename(ReadsinPeak = RiP)%>%
  pivot_longer(cols = c(ReadsoutofPeaks, ReadsinPeak), 
               names_to = 'Metric', values_to = 'Value')
df_frip = df_chipbar%>%
  group_by(ID)%>%
  summarise(Reads = unique(Reads),Frip = unique(Frip))
ggbarplot_rip = ggplot(df_chipbar, aes(y = ID, x = Value, fill = Metric))+
  paletteer::scale_fill_paletteer_d("nbapalettes::bulls", direction = -1)+
  geom_bar(position = "stack", stat = 'identity')+
  geom_label_repel(data = df_frip,
                  mapping = aes(x = Reads, y = ID,
                                label = paste0(Frip,"%")),
                  inherit.aes = F)+
  xlab('Number of Reads')+
  ylab('Sample')+
  ggtitle('Number of reads in and out of peaks')+
  theme_bw()
ggsave('barplot_readsinpeaks.png')

print("JOB DONE ChIPQC")

