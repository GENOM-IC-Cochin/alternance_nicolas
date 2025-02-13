## start ====
# renv::activate('~/projects/NGS20-001-chip3/')
# print(renv::status())
source('~/projects/NGS20-001-chip3/script/compare_module.R')
setwd("/datas/PROJETS/2020/NGS20-001-chip3/BAM")
print(getwd())
print('setup done, defining function')
analysis_chip_rna = function(mark='H3K4me3', comment=''){

  ## combining rna and chip ====
  print('start')
  print(mark)
  
  chip_datapath = paste0('diffbind/',mark,comment,'_anno.dat')
  print(chip_datapath)
  print(file.exists(chip_datapath))
  
  data_diffbind <- read.table(chip_datapath)
  data_rna <- read.table('rna/NGS23-005_Yremoved_analysis_1_deseq2_results_contrast_AJ_vs_EF10.tsv', header = T)

  data_inter <- inner_join(data_rna, data_diffbind, by = join_by(hgnc_symbol==symbol))%>%
    filter(!is.na(hgnc_symbol))%>%
    rename("log2FC_RNA"="log2FoldChange",
          "pvalue_RNA"="pvalue",
          "log2FC_ChIP"="Fold",
          "pvalue_ChIP"="p.value")%>%
    mutate(
      regulation = case_when(
        log2FC_RNA > 0 & log2FC_ChIP > 0 ~ "both up",
        log2FC_RNA < 0 & log2FC_ChIP < 0 ~ "both down",
        log2FC_RNA > 0 & log2FC_ChIP < 0 ~ "RNA up ChIP down",
        log2FC_RNA < 0 & log2FC_ChIP > 0 ~ "RNA down ChIP up",
        TRUE ~ "no_change"
      )
    )

  # write.table(data_inter, 'analysis/H3K4me3_ChIP_RNA_data.dat')

  ## upset difference RNA ChIP ====
  print('upset')
  print(mark)

  symbol_db <- data_diffbind$symbol%>%unique
  symbol_rna <- data_rna$hgnc_symbol%>%unique

  symbol_db <- symbol_db[symbol_db!=""]
  symbol_rna <- symbol_rna[symbol_rna!=""]

  symbol_db <- symbol_db[!is.na(symbol_db)]
  symbol_rna <- symbol_rna[!is.na(symbol_rna)]

  inter_symbols <- intersect(symbol_db, symbol_rna)
  which(is.na(inter_symbols))

  all_symbols <- list("ChIP"=symbol_db, "RNA-seq"=symbol_rna)
  mat <- make_comb_mat(all_symbols)
  up_db_rna <- UpSet(mat)
  png(paste0('analysis/', mark, comment, '_ChIP_RNA_upset.png'))
  plot(up_db_rna)
  dev.off()

  ## enrichment ====
  print('enrichment')
  print(mark)
  enrich_analysis(data_inter$geneId, paste0(mark, comment, '_ChIP-seq_RNA-seq'))

  ## barplot up/down regulated
  print('barplot')
  print(mark)
  barplot = ggplot(data_inter)+
    geom_bar(aes(x=regulation))+
    coord_flip()
  ggsave(paste0('analysis/', mark, comment, '_ChIP-seq_RNA-seq_regulation.png'),
         plot = barplot)

  ## volcano ====
  print('volcano chip')
  print(mark)
  
  volcly <- volcano_genes(data_inter$hgnc_symbol, data_inter$log2FC_RNA, data_inter$pvalue_RNA, 
                        title = paste0( mark, '_ChIP-seq_RNA-seq DB genes'), show_genes = -1)
  saveWidget(volcly, paste0('analysis/', mark, comment, "_ChIP-seq_RNA-seq_volcano.html"))
  
  ggvolc <- volcano_genes(data_inter$hgnc_symbol, data_inter$log2FC_RNA, data_inter$pvalue_RNA, 
                          title = paste0( mark, '_ChIP-seq_RNA-seq DB genes'), show_genes = 15)
  ggsave(paste0('analysis/', mark, '_ChIP-seq_RNA-seq_volcano.png'), plot = ggvolc)


  ## scatter plot ==========================
  print('scattergg')
  print(mark)
  scattergg = scattergg_compare(pvalue2 = data_inter$pvalue_ChIP,
                                pvalue1 = data_inter$pvalue_RNA,
                                log2FC2 = data_inter$log2FC_ChIP,
                                log2FC1 = data_inter$log2FC_RNA,
                                label1 = 'RNA-seq', label2 = 'ChIP-seq',
                                hgnc_symbol = data_inter$hgnc_symbol,
                                title = paste0(mark,' ChIP-seq and RNA-seq genes'),threshold = 0.05)
  ggsave(paste0('analysis/', mark, comment, '_RNA-seq_ChIP-seq_scattergg.png'),scattergg)

  print('scatterggly')
  print(mark)
  scatterly = scattergg%>%
    ggplotly()
  saveWidget(scatterly, paste0('analysis/', mark, comment, "_ChIP-seq_RNA-seq_scatterly.html"))
}

analysis_chip_rna('H3K4me3')
analysis_chip_rna('H4K20me3', '_noHchip')
analysis_chip_rna('H3K9me3', '_all')
