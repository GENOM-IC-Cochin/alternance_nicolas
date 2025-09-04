library(ggplot2)
library(ChIPQC) #, include.only = c("QCmetadata","QCmetrics", "ChIPQC", "ChIPQCreport"))
library(dplyr)#, include.only = c("rename", "mutate", "select", "%>%", "filter", "left_join"))

library(ggrepel, include.only = "geom_label_repel")
library(tidyr, include.only = c("separate", "pivot_longer", "unnest"))
library(stringr, include.only = c("str_extract", "str_detect", "str_replace"))
library(ChIPseeker, include.only = "covplot")
# library(parallel)

setwd("/datas/PROJETS/2020/NGS20-001/BAM") # setwd("workdir/BAM")
dir.create('ChIPQC')

# ================
# Make the samplesheet
# ================

bamfiles = list.files(getwd(),full.names=FALSE, pattern="^.*\\.bam$")
#' function that takes a bam filepath and gives the bed filepath in ../BED/
get_bedpath = function(bam){
  narrowsignature = 'H3K4me3'
  Peaks = paste0("../BED/",str_extract(bam, ".*(?=\\.bam$)"),
                 if_else(str_detect(bam, narrowsignature),"_peaks.narrowPeak","_peaks.broadPeak"))
  return(Peaks)
}
samplesheet = data.frame('bamReads'=bamfiles)%>%
  tidyr::separate(bamReads, into = c("Factor", "Tissue", "Replicate"), 
                  sep = "_", remove = F)%>%
  filter(str_detect(bamReads, 'Input', negate = T))%>%
  mutate(Condition = ifelse(Tissue=='AJ', 'MUT','WT'))%>%
  mutate(SampleID = str_extract(bamReads, ".*(?=\\.bam$)"))%>%
  mutate(Replicate = str_extract(Replicate, '(?<=Rep)\\d+'))%>%
  mutate(PeakCaller = 'narrowPeak')%>%
  mutate(Peaks = get_bedpath(bamReads), # build the bedfiles
         ControlID = str_replace(bamReads, Factor, 'Input'))%>% # build the Input file
  mutate(ControlID = if_else(file.exists(ControlID), ControlID, NA),  # remove the inputs that don't exists (CUT&Tag, CUT&RUN don't need inputs)
         Peaks = if_else(file.exists(Peaks), Peaks, NA)) # remove the beds that don't exist
print(samplesheet)

# ================
# run ChIPQC -> get reads, peaks, Frip, SSD, RelCC
# ================
print("making the report")
chipObj = ChIPQC(experiment = samplesheet)
print(chipObj)
save(chipObj, file = 'ChIPQC/chipObj.Rdata')

print("writing the report")
chipreport = ChIPQCreport(chipObj, reportName='ChIPQCreport', reportFolder = 'ChIPQC')
save(chipreport, file = 'ChIPQC/chipreport.Rdata')

## df with all the chipqc and samples infomation
df_chipqc = cbind(QCmetadata(chipObj), QCmetrics(chipObj))%>%
  left_join(samplesheet%>%
              dplyr::rename(bedPath=Peaks, ID=SampleID))%>%
  mutate(Peaks = as.double(Peaks))%>%
  dplyr::rename("Frip" = "RiP%")%>%
  mutate(ReadsinPeak = Reads*Frip/100)%>%
  mutate(ReadsoutofPeaks = Reads-ReadsinPeak)%>%
  mutate(ReadsperPeak = ReadsinPeak/Peaks)%>%
  select(!bamControl)
write.csv(df_chipqc, 'df_chipqc.csv')

# ================
# Make additionnal plots
# ================
#' Input: a bed filepath, Output: the width of all peaks (vector)
get_width_from_bed = function(bedpath){
  format = str_extract(bedpath, "(?<=\\.)(narrowPeak|broadPeak)")
  gr = rtracklayer::import(bedpath, format = format)
  return(width(gr))
}
#' save a boxplot of the all the peak widths for each sample
#' Input: list of bedpath, their IDs, a threshold to take only the peaks smaller than it (bp), Output: the width of all peaks (vector)
save_boxplot_width = function(bedpaths, ID, peaks_smaller_than = 10000, dir='ChIPQC'){
  df_widthpeak = data.frame(bedPath = bedpaths, ID = ID)%>%
    mutate(widthPeak = lapply(bedPath, get_width_from_bed))%>%
    tidyr::unnest(cols = widthPeak)%>%
    filter(widthPeak<peaks_smaller_than)
  ggbox_width = ggplot(df_widthpeak, aes(y = ID, x = widthPeak)) +
    geom_boxplot()
  ggsave("ChIPQC/boxplot_widthpeak.svg", width = 4, height = 4)
}
save_boxplot_width(df_chipqc$bedPath, df_chipqc$ID, peaks_smaller_than = 5000)


#'save a covplot (ChIPseeker) of a bed from the filepath
save_covplot = function(bedpath, dir='ChIPQC'){
  id = str_extract(basename(bedpath), ".*(?=_peaks\\.(broadPeak|narrowPeak))")
  ggcov = covplot(bedpath, title=id)
  ggsave(file.path(dir,paste0('covplot_', id, '.svg')), ggcov, width = 5, height = 5)
}
mapply(save_covplot, samplesheet$Peaks)


#' Barplots of the peaks, reads, and frip
save_barplots = function(df_chipqc, dir='ChIPQC'){
  ggbarplot_peaks = ggplot(df_chipqc)+
    geom_bar(aes(y = ID, x = Peaks), stat = 'identity')+
    ggtitle('Number of peaks')+
    theme_bw()
  ggsave(file.path(dir,'barplot_nb_peaks.svg'), ggbarplot_peaks, height = 4, width = 4)
  ggbarplot_reads = ggplot(df_chipqc)+
    geom_bar(aes(y = ID, x = Reads), stat = 'identity')+
    ggtitle('Number of reads')+
    theme_bw()
  ggsave(file.path(dir,'barplot_nb_reads.svg'), ggbarplot_reads, height = 4, width = 4)
  ggbarplot_frip = ggplot(df_chipqc)+
    geom_bar(aes(y = ID, x = Frip), stat = 'identity')+
    ggtitle('FRiP')+
    theme_bw()
  ggsave(file.path(dir,'barplot_frip.svg'), ggbarplot_frip, height = 4, width = 4)
}
save_barplots(df_chipqc)


#' Plot the number of reads hilighting the proportion that are in peaks: readsinPeak barplot
save_readsinpeak = function(df_chipqc, dir='ChIPQC'){
  df_readsinpeak = df_chipqc%>%
    select(ID, Reads, ReadsinPeak, Frip, ReadsoutofPeaks)%>%
    pivot_longer(cols = c(ReadsoutofPeaks, ReadsinPeak), 
                names_to = 'Metric', values_to = 'Value')
  df_frip <- df_readsinpeak %>% # for frip label
    distinct(ID, Reads, Frip)
  ggbarplot_rip = ggplot(df_readsinpeak, aes(y = ID, x = Value, fill = Metric))+
    paletteer::scale_fill_paletteer_d("nbapalettes::bulls", direction = -1)+
    geom_bar(position = "stack", stat = 'identity')+
    geom_label_repel(data = df_frip,
                    mapping = aes(x = Reads, y = ID,
                                  label = paste0(Frip,"%")),
                    inherit.aes = F, direction = "x")+
    xlab('Number of Reads')+
    ylab('Sample')+
    ggtitle('Number of reads in and out of peaks')+
    theme_bw()
  ggsave(file.path(dir,'barplot_readsinpeaks.png'))
}
save_readsinpeak(df_chipqc)


#' Plot the number of reads per peaks for each sample: readsPerPeaks
#' Number of reads in peaks / Number of peaks
save_readsperpeaks = function(df_chipqc, dir = 'ChIPQC'){
  ggplot(df_chipqc, aes(x = ReadsperPeak, y= ID))+
    geom_bar(stat = 'identity') + 
    ggtitle("Reads per Peaks") +
    ylab("Sample") + 
    xlab("Reads per Peaks") + 
    theme_bw()
  ggsave(file.path(dir,'boxplot_readsperpeaks.png'))
}
save_readsperpeaks(df_chipqc)

print("JOB DONE ChIPQC")
