library(ChIPseeker)
library(stringr)
library(clusterProfiler)
library(TxDb.Hsapiens.UCSC.hg38.knownGene)
source(epipipe_module.R)

setwd(dir = "workdir/BAM/diffbind/anno")

peak_anno_table = read.table('anno.dat')

## will perform different enrichment analysis and put the graphics in analysis/
enrich_analysis(peak_anno_table, title="ATAC-seq", n=15)