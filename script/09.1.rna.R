## start ====
source('~/projects/NGS20-001-chip3/script/compare_module.R')
setwd("/datas/PROJETS/2020/NGS20-001-chip3/BAM")
data_rna <- read.table('rna/NGS23-005_Yremoved_analysis_1_deseq2_results_contrast_AJ_vs_EF10.tsv', header = T)

data_rna$entrez_id <- mapIds(org.Hs.eg.db, keys = data_rna$hgnc_symbol, column = "ENTREZID", keytype = "SYMBOL", multiVals = "first")
data_rna = data_rna%>% # remove empty
  filter(!is.na(hgnc_symbol))%>%
  filter(!is.na(entrez_id))

## volcano ====
volcly <- volcano_genes(data_rna$hgnc_symbol, data_rna$log2FoldChange, data_rna$pvalue, 
                      title = 'RNA-seq DE genes', show_genes = -1)
saveWidget(volcly, "analysis/RNA_volcano.html")

volcgg <- volcano_genes(data_rna$hgnc_symbol, data_rna$log2FoldChange, data_rna$pvalue, 
                      title = 'RNA-seq DE genes', show_genes = 10)
ggsave('analysis/RNA_volcanoplot.png', volcgg)

## enrichment ====
# palettesForR::Firecode
enrich_analysis(data_rna$entrez_id, 'RNA-seq', n = 15, paletheme = "ggthemes::Sunset-Sunrise Diverging")

## plot the track?
# track1 = plotroi_trackviewer('diffbind/H3K4me3_report.bed', "chr15", 92393000, 92395700, title="Track", fast=FALSE)

data = data_rna%>%
  filter(pvalue<0.05 & abs(log2FoldChange) > 0.6)%>%
  select(ensembl_gene_id)
data$ensembl_gene_id%>%unique()%>%length()
