library(ChIPpeakAnno)
library(TxDb.Hsapiens.UCSC.hg38.knownGene)
library(stringr)
setwd("/datas/PROJETS/2020/NGS20-001-chip/BED/")
bedfiles = as.list(list.files(path = ".", pattern = "\\peaks.narrowPeak$"))

refanno = toGRanges(TxDb.Hsapiens.UCSC.hg38.knownGene)
for(bed in bedfiles){
    print(bed)
    peaks = toGRanges(bed, format = "narrowPeak")
    print(peaks)
    print(class(peaks))
    anno = annotatePeakInBatch(peaks, AnnotationData = refanno)
    png(paste(str_extract(bed, pattern="^.*(?=_)"),".png", sep = ""))
    pie1(table(anno$insideFeature))
    dev.off()
}

