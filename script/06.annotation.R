library(TxDb.Hsapiens.UCSC.hg38.knownGene)
library(ChIPseeker, include.only = c("annotatePeak", "plotAnnoBar", "plotDistToTSS", "plotAvgProf2","plotPeakProf2", "upsetplot", "vennpie"))
library(parallel, include.only = "mclapply")
library(ggplot2)
library(stringr, include.only = c("str_extract", "str_detect"))
library(dplyr)

#' Save plots to png files
#' 
#' @param peakanno A `csAnno` object or list of them (from `annotatePeak`)
#' @param label A label string (or vector of labels) used in filenames
#' @param dir Directory where to save the plots (default: "anno")
#' 
#' @return None. Saves plots as PNG files.
save_plots = function(peakanno, label, dir='ChIPseeker'){
    gganno = plotAnnoBar(peakanno)
    ggsave(file.path(dir, paste0("annobar_", label,".png")), gganno, 
            width = 3072, height = 1728, units = "px")
    
    gganno = plotDistToTSS(peakanno)
    ggsave(file.path(dir, paste0("disttoTSS_", label,".png")), gganno, 
            width = 3072, height = 1728, units = "px")
    
    if(!is.list(peakanno)){
        print(class(peakanno))
        gganno = ChIPseeker::upsetplot(peakanno, vennpie=TRUE)
        ggsave(file.path(dir, paste0("upsetvenn_", label,".png")), gganno, 
            width = 3072, height = 1728, units = "px")
    }
}

save_profiles = function(bedfiles, label, dir='ChIPseeker'){
    # gganno = plotAvgProf2(bedfiles, upstream = 3000, downstream = 3000, conf = 0.95,
    #            TxDb = TxDb.Hsapiens.UCSC.hg38.knownGene,
    #           facet = "row", nbin = 800)
    # ggsave(file.path(dir, paste0("avgprofile_", label,".png")), gganno, 
    #         width = 3072, height = 1728, units = "px")

    gganno = plotPeakProf2(bedfiles, upstream = 3000, downstream = 3000, conf = 0.95,
              type="start_site", by='gene', TxDb = TxDb.Hsapiens.UCSC.hg38.knownGene,
               nbin = 800)
    ggsave(file.path(dir, paste0("peakprofile_", label,".png")), gganno, 
            width = 3072, height = 1728, units = "px", stat = "heatmap")
}
setwd(dir = "/datas/PROJETS/2020/NGS20-001/BED")
dir.create('ChIPseeker')
bedfiles = unlist((list.files(path = ".", pattern = "peaks\\.(narrowPeak|broadPeak)$")), use.names = FALSE)
print(bedfiles)
labels = str_extract(bedfiles, ".*(?=_peaks\\.(narrowPeak|broadPeak)$)")
print(labels)
peakannolist = mclapply(bedfiles, FUN = annotatePeak, TxDb = TxDb.Hsapiens.UCSC.hg38.knownGene, verbose=TRUE)
names(peakannolist) = labels
save(peakannolist, file = "peakannolist.Rdata")

# testing
peakanno = annotatePeak("H3K4me3_AJ_Rep1_peaks.narrowPeak", TxDb = TxDb.Hsapiens.UCSC.hg38.knownGene)
save_plots(peakanno, "test")
save_profiles("H3K4me3_AJ_Rep1_peaks.narrowPeak", 'test')



# end testing



# mapply(save_plots, peakannolist, label = labels)
filtered_peakannolist = peakannolist[str_detect(labels, "H3K4me3")]
save_plots(filtered_peakannolist, "H3K4me3")
filtered_peakannolist = peakannolist[str_detect(labels, "H3K9me3")]
save_plots(filtered_peakannolist, "H3K9me3")