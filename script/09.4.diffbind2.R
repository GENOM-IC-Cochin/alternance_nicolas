## start ====
source('~/projects/NGS20-001-chip3/script/compare_module.R')
setwd("/datas/PROJETS/2020/NGS20-001-chip3/BAM")

analysis_2marks = function(filepath1 = 'diffbind/H3K4me3_anno.dat',
                           filepath2 = 'diffbind/H3K9me3_all_anno.dat',
                           label1 = 'H3K4me3', label2 = 'H3K9me3'){
  ## combining rna and chip ====
  print('start')
  
  diffanno1 = read.table(filepath1)%>%
    rename("log2FC"="Fold")%>%
    filter(!is.na(symbol))
  diffanno2 = read.table(filepath2)%>%
    rename("log2FC"="Fold")%>%
    filter(!is.na(symbol))
  diffanno_inter = inner_join(diffanno1, diffanno2, by = c("symbol","geneId"))%>%
    filter(!is.na(symbol))%>%
    mutate(
      regulation = case_when(
        log2FC.x > 0 & log2FC.y > 0 ~ "both up",
        log2FC.x < 0 & log2FC.y < 0 ~ "both down",
        log2FC.x > 0 & log2FC.y < 0 ~ "1 up 2 down",
        log2FC.x < 0 & log2FC.y > 0 ~ "1 down 2 up",
        TRUE ~ "no_change"
      )
    )
  
  write.table(diffanno_inter, paste0('analysis/', label1, '_', label2, '.dat'))
  
  ## upset difference RNA ChIP ====
  print('upset')
  print(mark)
  
  all_symbols <- list(diffanno1$symbol, diffanno2$symbol)
  names(all_symbols) = c(label1, label2)
  mat <- make_comb_mat(all_symbols)
  up_db_rna <- UpSet(mat)
  png(paste0('analysis/', label1, '_', label2, '_upset.png'))
  plot(up_db_rna)
  dev.off()
  
  ## enrichment ====
  print('enrichment')
  print(label1)
  print(label2)
  enrich_analysis(diffanno_inter$geneId, paste('mark', label1, label2, sep = '_'))
  
  ## barplot up/down regulated ====
  print('barplot')
  print(label1)
  print(label2)
  barplot = ggplot(diffanno_inter)+
    geom_bar(aes(x=regulation))+
    coord_flip()
  ggsave(paste0('analysis/', label1, '_', label2, '_regulation.png'),
         plot = barplot)
  
  ## volcano ====
  print('volcano chip')
  print(mark)
  volcly <- volcano_genes(diffanno_inter$symbol, diffanno_inter$log2FC.x, diffanno_inter$p.value.x, 
                          title = paste0(label1, '_', label2, ' DB genes'), show_genes = -1)
  ggvolc <- volcano_genes(diffanno_inter$symbol, diffanno_inter$log2FC.x, diffanno_inter$p.value.x, 
                          title = paste0(label1, '_', label2, ' DB genes'), show_genes = 15)
  ggsave(paste0('analysis/', label1, '_', label2, '_volcano.png'), 
         plot = ggvolc)
  saveWidget(volcly, paste0('analysis/', label1, '_', label2, '_volcano.html'))
  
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