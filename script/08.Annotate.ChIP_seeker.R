library(ChIPseeker)
library(stringr)
library(ReactomePA)
# library(clusterProfiler)
library(TxDb.Hsapiens.UCSC.hg38.knownGene)

setwd(dir = "/datas/PROJETS/2020/NGS20-001-chip/BED/")
bedfiles = as.list(list.files(path = ".", pattern = "\\peaks.narrowPeak$"))
# test = c("H3K4me3_AJ_Rep1_R1_peaks.narrowPeak", "H3K4me3_AJ_Rep2_R1_peaks.narrowPeak")
index = str_extract(string = bedfiles, pattern = "^.*(?=_)")
names(bedfiles) = index
txdb = TxDb.Hsapiens.UCSC.hg38.knownGene
print(bedfiles)
print("1")
peakannolist = lapply(bedfiles, FUN = annotatePeak, TxDb = txdb, verbose=TRUE)
save(peakannolist, file = "peakannolist.Rdata")

# pathway1 <- enrichPathway(as.data.frame(peakannolist)$geneId)

png(filename = "annoBar.png", width = "3072", height = "1728")
plotAnnoBar(peakannolist)

dev.off()

png(filename = "distToTSS.png", width = "3072", height = "1728")
plotDistToTSS(peakannolist)

# png(filename = "upsetplot.png", width = "3072", height = "1728")
# upsetplot(peakannolist, vennpie = TRUE)

print("2")
# png(filename = "AvgProf.png", width = "3072", height = "1728")
# plotAvgProf(peakannolist, xlim=c(-3000, 3000))

print("3")
# png(filename = "PeakProf.png", width = "3072", height = "1728")
# plotPeakProf2(peakannolist)

# print("4")
# genes = lapply(peakannolist, function(i) as.data.frame(i)$geneId)
# png(filename = "vennplot.png", width = "3072", height = "1728")
# vennplot(genes)

# print("5")
# peak = readPeakFile(bedfiles)
# gene = seq2gene(peak, TxDb = txdb)
# pathway1 = enrichPathway(gene)
# png(filename = "pathways.png", width = "3072", height = "1728")
# dotplot(pathway1)


dev.off()