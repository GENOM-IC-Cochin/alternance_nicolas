library(dplyr) # for data manipulation
library(stringr)

library(clusterProfiler) # for pathways ORA (over representation analysis)
library(msigdbr) # for Functional class scoring (FCS), specifically Gene Set Enrichment Analysis (GSEA)
# library(DOSE) # for Pathway topology analysis (PTA)

# library(trackViewer)
library(org.Hs.eg.db)
library(TxDb.Hsapiens.UCSC.hg38.knownGene)
library(ChIPseeker)

# for plots
library(ggplot2)
library(ggrepel)
library(paletteer)

## GENE ANALYSIS ======================
## KEGG, Reactome, DO, GO, Hallmark

## function input a string annotation and output the string simple annotation
## 
simplify_anno <- function(annotation){
  simpleanno <- str_extract(annotation, ".*(?= \\(.*\\))|.*")
  return(simpleanno)
}

## function to add the annotation to a Grange (in: grange, out: df) (anno to diffbind report)
add_anno <- function(bedObj){
  if(class(bedObj)=="data.frame"){
    bedObj <- GRanges(bedObj)
  }
  annoObj <- annotatePeak(bedObj, TxDb = TxDb.Hsapiens.UCSC.hg38.knownGene)
  annodf <- annoObj%>% 
    as.data.frame()%>%
    mutate(simpleanno=simplify_anno(annotation))%>%
    mutate(symbol=entrezid2symbol(geneId))
  return(annodf)
}

#'If there are duplicate genes, add duplicate symbols so that we can mutate it.
entrezid2symbol <- function(entrezid){ ## clusterProfiler and org.Hs.eg.db
  dico = bitr(entrezid, fromType = "ENTREZID", toType = "SYMBOL", OrgDb = org.Hs.eg.db, drop = F) # get unique symbol
  df = data.frame(ENTREZID=as.character(entrezid))
  res = left_join(df, dico, by="ENTREZID") # put them in front of all the entrezid
  return(res$SYMBOL)
}
symbol2entrezid <- function(symbol){ ## clusterProfiler and org.Hs.eg.db
  dico = bitr(symbol, fromType = "SYMBOL", toType = "ENTREZID", OrgDb = org.Hs.eg.db, drop = F) # get unique symbol
  df = data.frame(SYMBOL=symbol)
  res = left_join(df, dico, by="SYMBOL") # put them in front of all the entrezid
  return(res$ENTREZID)
}

# Volcano plot from a df genename:log2foldchange:pvalue
volcano_genes <- function(genesymbol,logfold,pvalue, title, 
                          show_genes=-1, fold_threshold=0.6, pvalue_threshold=0.5){
  df <- data.frame(genesymbol, logfold, pvalue)%>%
    mutate(logpval=(-log(pvalue, 10)))
  df$diffexpressed <- "NO"
  df$diffexpressed[df$logfold > fold_threshold & 
                     df$pvalue < pvalue_threshold] <- "UP"
  df$diffexpressed[df$logfold < -fold_threshold & 
                     df$pvalue < pvalue_threshold] <- "DOWN"
  
  if(show_genes>=0){ ## take the first few genes
    df$label <- NA
    df_sorted <- df[order(df$logpval,decreasing = T), ]  # Sort by p-value (logpval)
    top_10_genes_symbol <- unique(df_sorted$genesymbol)[1:show_genes]
    df$label[df$genesymbol %in% top_10_genes_symbol] <- df$genesymbol[df$genesymbol %in% top_10_genes_symbol]
  } else{
    df$label <- genesymbol
  }
  
  ggObj = ggplot(df, aes(x=logfold, y=logpval, label=label,text = pvalue)) + 
    geom_point(aes(col=diffexpressed))+
    paletteer::scale_color_paletteer_d("nbapalettes::celtics")+
    # geom_text(color="#BA0C2FFF", show.legend = F, nudge_y = 1)+
    ylab("-log10(pvalue)")+
    xlab('log2FoldChange')+
    labs(color=str_wrap('Differentially expressed', width = 10))+
    ggtitle(title)+
    # theme_classic() +
    # theme_dark() +
    theme_light()
    # theme_gray() +
    theme(axis.title.y = element_text(angle = 90, vjust = 0.5, hjust = 0.5))
  
  if(show_genes>=0){
    ggObj = ggObj+
      geom_text(color="#BA0C2FFF", show.legend = F, nudge_y = 1)
  } else{
    ggObj = ggObj%>%
      ggplotly(tooltip = c("label","logfold","logpval","pvalue","diffexpressed"))
  }
  # print(df)
  return(ggObj)
}

## input: geneIds separated by '/', output: gene symbols separated by '/' 
enrich_add_symbol = function(geneIdstr){
  geneIds = unlist(str_split(geneIdstr, "/"))
  symbols = entrezid2symbol(geneIds)
  symbolslash = paste(symbols, collapse = '/')
  return(symbolslash)
}

## ----------------------------
## makes a barplot
## input: enrichment analysis
## output: ggplot object
## ----------------------------
enrich_barplot = function(enrich_results, title, subtitle="", n=15, paletheme = "ggthemes::Sunset-Sunrise Diverging", is_symbol=F){
  ## prepare the df for the barplot
  df = as.data.frame(enrich_results)%>%
    mutate(Description = stringr::str_wrap(Description, width = 20))%>%
    head(.,n) ## select only the n most enriched
  
  ## here use pvalue or p.adjust in reorder, fill and label
  ggobj = ggplot(df, aes(x = reorder(Description, -p.adjust), y = Count, fill = p.adjust, label = format(p.adjust, scientific=T, digits=3))) +
    geom_bar(stat = "identity") +
    coord_flip() +
    labs(title = title, x = "Pathway", y = "Count", subtitle = subtitle) +
    geom_label_repel(direction="x")+
    paletteer::scale_fill_paletteer_c(paletheme, direction=-1)
  return(ggobj)
}

## ----------------------------
## Adds symbol to enrichanalysis and exports in csv
## input: enrichment analysis
## ----------------------------
enrich_csv = function(enrich_results, out_dir, filename, is_entrez=T){
  enrich_results = as.data.frame(enrich_results)
  ## add symbols if necessary (hallmarks doesn't need it)
  if(is_entrez){
    enrich_results = enrich_results%>%
      mutate(geneSymbol=unlist(lapply(geneID, enrich_add_symbol)))
  }
  ## export the dataframe
  filepath =  file.path(out_dir, str_replace_all(filename, " ", "_")) ## title-subtitle.csv, replace the spaces by _
  write.csv(enrich_results, filepath)
}

## ----------------------------
## Perform enrichment Over-Representation Analysis
## Input: vector of entrezid
## Writes graphics and csv to out_dir
## ----------------------------
enrich_analysis = function(entrezid, title='', subtitle='', n=15, out_dir = 'analysis', paletheme = "ggthemes::Sunset-Sunrise Diverging"){
  if (!dir.exists(out_dir)) {
    dir.create(out_dir)
  } else {
    print(paste0(out_dir,' exists'))
  }
  
  # kegg
  kegg_enrich <- enrichKEGG(gene = entrezid, organism = "hsa",  
                            pAdjustMethod = "BH", pvalueCutoff = 0.05)
  kegg_barplot = enrich_barplot(kegg_enrich, 'KEGG Pathway Enrichment', paste0(title, subtitle), n=n, paletheme = paletheme)
  enrich_csv(kegg_enrich, out_dir, paste0(title, '_kegg.csv'))
  ggsave(paste0(out_dir, '/', title, '_kegg.png'), plot = kegg_barplot, height = 7, width = 7)
  
  # reactome
  reactome_enrich <- enrichPathway(gene = entrezid, 
                                   pAdjustMethod = "BH", pvalueCutoff = 0.05)
  reactome_barplot = enrich_barplot(reactome_enrich, 'Reactome Pathway Enrichment', 
                                    paste0(title, subtitle), n=n, paletheme = paletheme)
  enrich_csv(reactome_enrich, out_dir, paste0(title, '_reactome.csv'))
  ggsave(paste0(out_dir, '/', title, '_reactome.png'), plot = reactome_barplot, height = 7, width = 7)
  
  # disease ontology
  do_enrich <- enrichDO(gene = entrezid, pAdjustMethod = "BH", pvalueCutoff = 0.05)
  do_barplot = enrich_barplot(do_enrich, 'Disease Ontology', 
                              paste0(title, subtitle), n=n, paletheme = paletheme)
  enrich_csv(do_enrich, out_dir, paste0(title, '_do.csv'))
  ggsave(paste0(out_dir, '/', title, '_do.png'), plot = do_barplot, height = 7, width = 7)
  
  # gene ontology biological processes
  go_bp_enrich <- enrichGO(gene = entrezid, OrgDb = org.Hs.eg.db, 
                           ont = "BP", pAdjustMethod = "BH", pvalueCutoff = 0.05, )
  go_bp_barplot = enrich_barplot(go_bp_enrich, 'Gene Ontology Biological Processes', 
                                 paste0(title, subtitle), n=n, paletheme = paletheme)
  enrich_csv(go_bp_enrich, out_dir, paste0(title, '_go_bp.csv'))
  ggsave(paste0(out_dir, '/', title, '_go_bp.png'), plot = go_bp_barplot, height = 7, width = 7)
  # gene ontology molecular functions
  go_mf_enrich <- enrichGO(gene = entrezid, OrgDb = org.Hs.eg.db, 
                           ont = "MF", pAdjustMethod = "BH", pvalueCutoff = 0.05)
  go_mf_barplot = enrich_barplot(go_mf_enrich, 'Gene Ontology Molecular Functions', 
                                 paste0(title, subtitle), n=n, paletheme = paletheme)
  enrich_csv(go_mf_enrich, out_dir, paste0(title, '_go_mf.csv'))
  ggsave(paste0(out_dir, '/', title, '_go_mf.png'), plot = go_mf_barplot, height = 7, width = 7)
  # gene ontology cellular compartment
  go_cc_enrich <- enrichGO(gene = entrezid, OrgDb = org.Hs.eg.db, 
                           ont = "CC", pAdjustMethod = "BH", pvalueCutoff = 0.05)
  go_cc_barplot = enrich_barplot(go_cc_enrich, 'Gene Ontology Cellular Compartment', 
                                 paste0(title, subtitle), n=n, paletheme = paletheme)
  enrich_csv(go_cc_enrich, out_dir, paste0(title, '_go_cc.csv'))
  ggsave(paste0(out_dir, '/', title, '_go_cc.png'), plot = go_cc_barplot, height = 7, width = 7)
  
  #hallmark
  hallmark_sets <- msigdbr(species = "Homo sapiens", collection = "H")
  hallmark_sets_list <- split(hallmark_sets$gene_symbol, hallmark_sets$gs_name)
  term2gene_df <- data.frame(
    gs_name = rep(names(hallmark_sets_list), sapply(hallmark_sets_list, length)),
    gene_symbol = unlist(hallmark_sets_list)
  )
  symbol = entrezid2symbol(entrezid)
  hallmark_enrich <- enricher(gene = symbol, TERM2GENE = term2gene_df, 
                              pAdjustMethod = "BH", pvalueCutoff = 0.05)%>%
    mutate(Description = gsub("_", " ", Description))
  print(hallmark_enrich)
  hallmark_barplot = enrich_barplot(hallmark_enrich, 'Hallmark', 
                                    paste0(title, subtitle), n=n, paletheme = paletheme, is_symbol=T)
  ggsave(paste0(out_dir, '/', title, '_hallmark.png'), plot = hallmark_barplot, height = 7, width = 7)
  enrich_csv(hallmark_enrich, out_dir, paste0(title, '_hallmark.csv'), is_entrez = F)
}


## rerun enrich_analysis to regenerate the graphs without recalculating the pathways
re_enrich_analysis = function(title='', subtitle='', n=15, out_dir = 'analysis', paletheme = "ggthemes::Sunset-Sunrise Diverging"){
  if (!dir.exists(out_dir)) {
    dir.create(out_dir)
  } else {
    print(paste0(out_dir,' exists'))
  }
  
  # kegg
  kegg_enrich <- read.csv(paste0(out_dir, "/", title, '_kegg.csv'))
  kegg_barplot = enrich_barplot(kegg_enrich, 'KEGG Pathway Enrichment', paste0(title, subtitle), n=n, paletheme = paletheme)
  ggsave(paste0(out_dir, '/', title, '_kegg.png'), plot = kegg_barplot, height = 7, width = 7)
  
  # reactome
  reactome_enrich <- read.csv(paste0(out_dir, "/", title, '_reactome.csv'))
  reactome_barplot = enrich_barplot(reactome_enrich, 'Reactome Pathway Enrichment',
                                    paste0(title, subtitle), n=n, paletheme = paletheme)
  ggsave(paste0(out_dir, '/', title, '_reactome.png'), plot = reactome_barplot, height = 7, width = 7)
  
  # disease ontology
  do_enrich <- read.csv(paste0(out_dir, "/", title, '_do.csv'))
  do_barplot = enrich_barplot(do_enrich, 'Disease Ontology',
                              paste0(title, subtitle), n=n, paletheme = paletheme)
  ggsave(paste0(out_dir, '/', title, '_do.png'), plot = do_barplot, height = 7, width = 7)
  
  # gene ontology biological processes
  go_bp_enrich <- read.csv(paste0(out_dir, "/", title, '_go_bp.csv'))
  go_bp_barplot = enrich_barplot(go_bp_enrich, 'Gene Ontology Biological Processes',
                                 paste0(title, subtitle), n=n, paletheme = paletheme)
  ggsave(paste0(out_dir, '/', title, '_go_bp.png'), plot = go_bp_barplot, height = 7, width = 7)
  # gene ontology molecular functions
  go_mf_enrich <- read.csv(paste0(out_dir, "/", title, '_go_mf.csv'))
  go_mf_barplot = enrich_barplot(go_mf_enrich, 'Gene Ontology Molecular Functions',
                                 paste0(title, subtitle), n=n, paletheme = paletheme)
  ggsave(paste0(out_dir, '/', title, '_go_mf.png'), plot = go_mf_barplot, height = 7, width = 7)
  # gene ontology cellular compartment
  go_cc_enrich <- read.csv(paste0(out_dir, "/", title, '_go_cc.csv'))
  go_cc_barplot = enrich_barplot(go_cc_enrich, 'Gene Ontology Cellular Compartment',
                                 paste0(title, subtitle), n=n, paletheme = paletheme)
  ggsave(paste0(out_dir, '/', title, '_go_cc.png'), plot = go_cc_barplot, height = 7, width = 7)
  
  #hallmark
  hallmark_enrich <- read.csv(paste0(out_dir, "/", title, '_hallmark.csv'))
  print(hallmark_enrich)
  hallmark_barplot = enrich_barplot(hallmark_enrich, 'Hallmark', 
                                    paste0(title, subtitle), n=n, paletheme = paletheme, is_symbol=T)
  ggsave(paste0(out_dir, '/', title, '_hallmark.png'), plot = hallmark_barplot, height = 7, width = 7)
}

## input a csv for a pathway type (like biological processes), exported by enrich_analysis, and used by re_enrich_analysis
## output a csv file with each significant pathway with all the genes associated
extract_pathways = function(csvfile, outfile){
  ## import enrichment from csv
  enrichment = read.csv(csvfile)
  if(!('geneSymbol' %in% colnames(enrichment))){ # if there is only the geneID and not geneSymbol its hallmark rename it
    enrichment = enrichment%>%
      mutate(geneSymbol = geneID)
  }
  
  ## put the pathways in column and genes as rows with NA to fill
  genesPerPathways = enrichment%>%
    dplyr::select(geneSymbol, Description)%>%
    separate_rows(geneSymbol, sep = "/")%>%
    group_by(Description) %>% # create a row
    mutate(row = row_number())%>% # to give unique identifiers
    pivot_wider(names_from = Description, values_from = geneSymbol)%>% # to pivot
    dplyr::select(-row) # delete the row

  ## export the genes per pathways
  write.csv(genesPerPathways, outfile)
}


## ggplot scatter function
scattergg_compare = function(pvalue1, pvalue2, log2FC1, log2FC2, label1, label2, 
                             hgnc_symbol, title, threshold=0.05){
  df = data.frame(pvalue1=pvalue1, pvalue2=pvalue2, log2FC1=log2FC1,
                  log2FC2=log2FC2, hgnc_symbol=hgnc_symbol)
  # print(df)
  scattergg = ggplot(df%>%filter(pvalue2<threshold & pvalue1<threshold), 
                     aes(x=log2FC1, y=log2FC2, 
                         col=pvalue2, text=hgnc_symbol))+
    geom_point(aes(size=pvalue1)) +
    geom_smooth(method = "lm", se = FALSE, col = "black") +
    labs(x=paste0(label1,' logFC'), y=paste0(label2,' logFC'), 
         color=paste0(label2, ' pvalue'), size=paste0(label1, ' pvalue'),
         title=title) +
    
    paletteer::scale_color_paletteer_c("ggthemes::Sunset-Sunrise Diverging", 
                                       direction = -1) +
    # ggCyberPunk::theme_cyberpunk(legend.position = "right") +
    theme(axis.title.y = element_text(angle = 90, vjust = 0.5, hjust = 0.5))
  return(scattergg)
}

plotroi_trackviewer = function(grangepath='diffbind/H3K4me3_report.bed', chr='chr15', 
                               start=92393000, end=92395700, title="Track", fast=FALSE){
  roi <- GRanges(seqnames = chr, IRanges(start = start, end = end))
  
  gr = import.bed(grangepath)
  subset_gr <- gr[gr %over% roi]
  print(length(subset_gr))
  peak_track <- DataTrack(subset_gr, genome = 'hg38', name = "Peaks", 
                          type = "histogram", col = "blue", ylim = c(0, 1))

  if(fast){
    txdb <- TxDb.Hsapiens.UCSC.hg38.knownGene
    all_genes <- GenomicFeatures::genes(txdb)
    db_gene <- all_genes[all_genes %over% roi]
  } else {db_gene = TxDb.Hsapiens.UCSC.hg38.knownGene}

  gene_track <- GeneRegionTrack(db_gene, chromosome = chr, name = 'Genes',
                                from = start, to = end,
                                showId = T, # Show gene names
                                fontcolor = "black", # Color of gene names
                                fontsize = 10,  # Font size of gene names
                                geneSymbol = TRUE,
                                transcriptAnnotation='symbol') # show symbol not transcript ensemblid
  gtrack <- GenomeAxisTrack()
  itrack <- IdeogramTrack(genome = 'hg38', chromosome = chr) ## needs internet connection
  return(plotTracks(list(peak_track, gene_track, gtrack, itrack),
             from = start, to = end, main = title))
}