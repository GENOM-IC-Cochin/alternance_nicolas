## start ====
source('~/projects/NGS20-001-chip3/script/compare_module.R')
setwd("/datas/PROJETS/2020/NGS20-001-chip3/BAM")

analysis_chip = function(mark='H3K4me3', comment=''){
  print(mark)
  print(comment)
  data_diffbind <- read.table(paste0('diffbind/', mark, comment, '_anno.dat'))
  
  ## volcano ====
  volcly <- volcano_genes(data_diffbind$symbol, data_diffbind$Fold, data_diffbind$p.value, 
                          title = paste0('ChIP-seq ',mark, ' DE genes'), show_genes = -1)
  saveWidget(volcly, paste0("analysis/ChIP-seq_", mark, comment, "_volcanoplot.html"))
  
  volcgg <- volcano_genes(data_diffbind$symbol, data_diffbind$Fold, data_diffbind$p.value, 
                          title = paste0('ChIP-seq ',mark, ' DE genes'), show_genes = 10)
  ggsave(paste0("analysis/ChIP-seq_", mark, comment, "_volcanoplot.png"), volcgg)
  
  
  ## enrichment ====
  enrich_analysis(data_diffbind$geneId, paste0('ChIP-seq_', mark))
}

analysis_chip('H3K4me3','')
analysis_chip('H3K9me3','_all')
analysis_chip('H4K20me3','_noHchip')

# track1 = plotroi_trackviewer('diffbind/H3K4me3_report.bed',
#                              "chr15", 92393000, 92396000, title="Track", fast=FALSE)
# "chr15", 92393000, 92395700