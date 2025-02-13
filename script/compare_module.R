library(ggplot2)
library(stringr)
library(rtracklayer)
library(ChIPQC)
library(ChIPpeakAnno)
library(TxDb.Hsapiens.UCSC.hg38.knownGene)
library(parallel)
library(dplyr)
library(UpSetR)
library(ChIPseeker)
library(ComplexHeatmap)
library(org.Hs.eg.db)
library(clusterProfiler)
library(topGO)
library(gridExtra)
library(tidyr)
library(GenomicRanges)
library(ReactomePA)
library(ggdist)
library(VennDiagram)
library(ChIPQC, quietly = TRUE, verbose = FALSE)
library(paletteer)
# library(colortools) ## very old
library(ggcats)
library(ggdogs)
library(ggCyberPunk)

library(Gviz)
library(patchwork)
library(htmlwidgets)
library(plotly)
library(enrichplot)  
library(DOSE) 
library(fgsea)
library(msigdbr)
txdb = TxDb.Hsapiens.UCSC.hg38.knownGene
print("LIBRARIES LOADED")

## FILE COMPARISON TOOLS ======================

## function to get the intersection from 2 bed gives 4 bed
get_inter = function(l.BED){
  inter_PC1 = subsetByOverlaps(l.BED[[1]], l.BED[[2]])
  names(inter_PC1) <- NULL
  inter_PC2 = subsetByOverlaps(l.BED[[2]], l.BED[[1]])
  names(inter_PC2) <- NULL
  PC1 = l.BED[[1]][which(!l.BED[[1]] %in% inter_PC1)]
  PC2 = l.BED[[2]][which(!l.BED[[2]] %in% inter_PC2)]
  rep = list(PC1, inter_PC1, inter_PC2, PC2)
  name1 = names(l.BED)[1]
  name2 = names(l.BED)[2]
  names(rep) = c(name1, paste0("inter_",name1), paste0("inter_",name2), name2)
  return(rep)}

## function to get annobar from 2 lists of bedfiles 2
bedfiles_to_annobar <- function(files1, files2, title, name1="chip", name2="H", format='narrowPeak', inter=F){
    print(files1)
    print(files2)

    ## get the bed
    print("getting bed")
    bed1 <- unlist(mcmapply(import, files1, format=format, mc.cores = 6))
    bed2 <- unlist(mcmapply(import, files2, format=format, mc.cores = 6))

    ## fuse them
    print("fusing bed")
    fbed1 <- unlist(as(bed1,"GRangesList"))%>% GenomicRanges::reduce()
    fbed2 <- unlist(as(bed2,"GRangesList"))%>% GenomicRanges::reduce()
    # fbed1 <- unlist(bed1, use.names=F)
    # fbed2 <- unlist(bed2, use.names=F)

    ## make a list of the two fused bed
    print("list bed")
    lbed <- list(fbed1, fbed2)
    names(lbed) <- c(name1, name2)

    ## if inter, get intersection
    if(inter){
        lbed <- get_inter(lbed)
    }

    ## annotate
    print("annotate bed")
    peakAnnoList <- lapply(lbed, annotatePeak, TxDb=txdb,
                       tssRegion=c(-3000, 3000), verbose=FALSE)

    ## plotannobar
    print("annobar bed")
    dannobar <- plotAnnoBar(peakAnnoList, title=title)
    return(dannobar)
}

## function to get barplot plot of length (number of peaks) from a list of beds (named)
histlen_from_lbed <- function(lbed){
    print(lbed)
    len_bed <- unlist(lapply(lbed, length))
    print(len_bed)
    df <- data.frame(
    Category = names(len_bed),
    Value = (len_bed)
    )
    plt <- ggplot(df, aes(x=Category, y=Value)) + geom_bar(stat = "identity")
    return(plt)
}

## function to get length barplot from a list of 2 bedfiles (if inter, then take 2 beds and inter to have 4)
bedfiles_to_histlen <- function(files1, files2, title, name1="chip", name2="H", format='narrowPeak', inter=F){
    print(files1)
    print(files2)

    ## get the bed
    print("getting bed")
    bed1 <- unlist(mcmapply(import, files1, format=format, mc.cores = 6))
    bed2 <- unlist(mcmapply(import, files2, format=format, mc.cores = 6))

    ## fuse them
    print("fusing bed")
    fbed1 <- unlist(as(bed1,"GRangesList"))%>% GenomicRanges::reduce()
    fbed2 <- unlist(as(bed2,"GRangesList"))%>% GenomicRanges::reduce()

    ## make a list of the two fused bed
    print("list bed")
    lbed <- list(fbed1, fbed2)
    names(lbed) <- c(name1, name2)

    ## if inter, get intersection
    if(inter){
        lbed <- get_inter(lbed)
    }

    ## upset
    print("hist bed")
    histlen <- histlen_from_lbed(lbed)
    return(histlen)
}

## function input a string annotation and output the simple annotation
simplify_anno <- function(annotation){
  simpleanno <- str_extract(annotation, ".*(?= \\(.*\\))|.*")
  return(simpleanno)
}

convert_ids_to_symbols<- function(gene_ids, from_type = "ENTREZID", to_type = "SYMBOL") {
  # Use AnnotationDbi::select to map between gene IDs and symbols/names
  gene_info <- AnnotationDbi::select(org.Hs.eg.db, keys = gene_ids, columns = to_type, keytype = from_type)
  
  # Remove duplicates by keeping only the first occurrence of each key (gene ID)
  # gene_info <- gene_info[!duplicated(gene_info$ENTREZID), ]
  
  # Return the vector of converted gene symbols/names
  return(gene_info[[to_type]])
}

## function to add the annotation to a Grange (in: grange, out: df)
add_anno <- function(bedObj){
  if(class(bedObj)=="data.frame"){
    bedObj <- GRanges(bedObj)
  }
  annoObj <- annotatePeak(bedObj, TxDb = txdb)
  annodf <- annoObj%>% 
    as.data.frame()%>%
    mutate(simpleanno=simplify_anno(annotation))%>%
    mutate(symbol=entrezid2symbol(geneId))
    # mutate(symbol=convert_entrez_to_symbol_biomart(geneId))
    # mutate(symbol=geneid2symbol(geneId))
  return(annodf)
}

## function to get barplot of frip from a list of bamfiles and bedfiles
barplot_frip <- function(bamfiles, bedfiles){
    
}

## function to get boxplot of frip from 2 lists of bamfiles and bedfiles
boxplot_frip <- function(bamfiles1, bedfiles1, bamfiles2, bedfiles2){
    
}


## TEXT TREATMENT ======================

## filename and typeinfo, give the info (mark, cond, method, rep, id)
info_from_name <- function(filename, typeinfo){
  ordertypes = c("mark","cond","method","rep","id")
  idxinfo = which(ordertypes==typeinfo)
  lname <-  strsplit(str_extract(filename, ".*(?=\\..*)"), "_")
  return(lname[[idxinfo]])
}

## input a number output an info
int_info <- function(num, typeinfo, col_bed=col_bed){
  # get name from num
  name = col_bed[[num]]
  
  # get info from name
  info = info_from_name(name, typeinfo)
  return(info)
}

vec_int_info <- function(vecnum, typeinfo, col_bed=col_bed){
  return(lapply(vecnum, int_info))
}


## GENE TREATMENT ======================

# Function to get the gene location
get_gene_location <- function(geneid, txdb) {
  # Get the gene annotations
  genes <- genes(txdb)
  
  # Find the gene by its name (assuming gene_name is the symbol or ID)
  gene_info <- subset(genes, gene_id == geneid)
  
  # Check if the gene was found
  if (nrow(gene_info) == 0) {
    return(paste("Gene", geneid, "not found in the TxDb object"))
  }
  
  # Get the start and end locations of the gene
  gene_start <- gene_info$start
  gene_end <- gene_info$end
  
  # Return the start and end locations
  return(data.frame(gene_name = gene_name, start = gene_start, end = gene_end))
}


convert_symbols_to_ids <- function(symbols) {
  # Use AnnotationDbi::select to map symbols to gene IDs (ENTREZID)
  gene_info <- AnnotationDbi::select(org.Hs.eg.db, keys = symbols, columns = "ENTREZID", keytype = "SYMBOL", multiVals = "first")
  
  # Return a vector of gene IDs
  return(gene_info$ENTREZID)
}

# Function to convert Entrez Gene IDs to Gene Symbols using biomaRt
convert_entrez_to_symbol_biomart <- function(entrez_ids) {
  library(biomaRt)
  
  # Connect to the Ensembl database using biomaRt
  mart <- useMart("ENSEMBL_MART_ENSEMBL", dataset = "hsapiens_gene_ensembl")
  
  # Query biomaRt to get Gene Symbols corresponding to Entrez Gene IDs
  result <- getBM(attributes = c("entrezgene_id", "hgnc_symbol"),
                  filters = "entrezgene_id",
                  values = entrez_ids,
                  mart = mart)
  
  # Return the resulting data frame with Entrez Gene IDs and corresponding Gene Symbols
  return(result$hgnc_symbol)
}


entrezid2symbol <- function(entrezid){ ## clusterProfiler and org.Hs.eg.db
  dico = bitr(entrezid, fromType = "ENTREZID", toType = "SYMBOL", OrgDb = org.Hs.eg.db, drop = F) # get unique symbol
  df = data.frame(ENTREZID=entrezid)
  res = left_join(df, dico, by="ENTREZID") # put them in front of all the entrezid
  return(res$SYMBOL)
}
symbol2entrezid <- function(symbol){ ## clusterProfiler and org.Hs.eg.db
  dico = bitr(symbol, fromType = "SYMBOL", toType = "ENTREZID", OrgDb = org.Hs.eg.db, drop = F) # get unique symbol
  df = data.frame(SYMBOL=symbol)
  res = left_join(df, dico, by="SYMBOL") # put them in front of all the entrezid
  return(res$ENTREZID)
}


## GENE ANALYSIS ======================
## KEGG, Reactome, DO, GO, Hallmark

symbol_GO_barplot <- function(gene_symbols){  # clusterprofiler
  # Perform GO enrichment analysis (Biological Process)
  go_enrich <- enrichGO(gene = gene_symbols, 
                        OrgDb = org.Hs.eg.db,  # Human genome database
                        keyType = "SYMBOL",     # Input gene symbols
                        ont = "BP",             # Biological Process (can be MF for Molecular Function, CC for Cellular Component)
                        pAdjustMethod = "BH",   # Adjust p-value method
                        qvalueCutoff = 0.05)    # FDR cutoff
  
  # Visualize the results
  barplot(go_enrich, showCategory = 10)
  
  ## heatmap ?
}

remove_dups = function(entrezid, logfold){
  entrezid <- unlist(entrezid, use.names=TRUE)
  logfold <- unlist(logfold, use.names=TRUE)
  
  entrezid <- entrezid[order(abs(logfold), decreasing = T)]
  logfold <- logfold[order(abs(logfold), decreasing = T)]
  
  logfold = logfold[!duplicated(entrezid)]
  entrezid = entrezid[!duplicated(entrezid)]
  
  
}

symbol_fgsea_barplot <- function(entrezid, logfold, organism="human") { # fgsea
  entrezid <- unlist(entrezid, use.names=TRUE)
  logfold <- unlist(logfold, use.names=TRUE)
  logfold <- logfold[which(!is.na(entrezid))]
  entrezid <- entrezid[which(!is.na(entrezid))]

  entrezid <- entrezid[order(abs(logfold), decreasing = T)]
  logfold <- logfold[order(abs(logfold), decreasing = T)]
  
  logfold = logfold[!duplicated(entrezid)]
  entrezid = entrezid[!duplicated(entrezid)]

  names(logfold) = entrezid
  
  logfold = logfold[order(logfold)]
  
  msigdb_genesets <- msigdbr(species = organism)

  fgsea_results <- fgsea(pathways = msigdb_genesets, 
                         stats = logfold, 
                         minSize = 15,  # Min size of pathway for consideration
                         maxSize = 500)  # Max size of pathway
  print("3")
  top_pathways <- fgsea_results %>%
    arrange(padj) %>%
    head(10)  # Adjust to get the top N pathways
  
  path_barplot <- ggplot(top_pathways, aes(x = reorder(pathway, NES), y = NES)) +
    geom_bar(stat = "identity", fill = "skyblue") +
    coord_flip() +
    xlab("Pathway") +
    ylab("Normalized Enrichment Score (NES)") +
    ggtitle("Top 10 Enriched Pathways") +
    theme_minimal()
  return(path_barplot)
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
    # ggCyberPunk::theme_cyberpunk(legend.position = "right") +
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

enrich_barplot = function(enrich_results, title, subtitle, n=15, paletheme = "ggthemes::Sunset-Sunrise Diverging"){
  # title="KEGG Pathway Enrichment"
  # subtitle = 'RNA-seq AJ vs EF10'
  df = as.data.frame(enrich_results)%>%
    mutate(Description = str_wrap(Description, width = 20))%>%
    head(.,n)
  
  ## here use pvalue or p.adjust in reorder, fill and label
  ggobj = ggplot(df, aes(x = reorder(Description, -pvalue), y = Count, fill = pvalue, label = format(pvalue, scientific=T, digits=3))) +
    geom_bar(stat = "identity") +
    coord_flip() +
    labs(title = title, x = "Pathway", y = "Count", subtitle = subtitle) +
    geom_text(color="black") +
    paletteer::scale_fill_paletteer_c(paletheme, direction=-1)
  return(ggobj)
}

enrich_analysis = function(entrezid, title='RNA-seq', n=15, paletheme = "ggthemes::Sunset-Sunrise Diverging"){
  # kegg
  kegg_enrich <- enrichKEGG(gene = entrezid, organism = "hsa", 
                            pAdjustMethod = "BH", qvalueCutoff = 0.05)
  kegg_barplot = enrich_barplot(kegg_enrich, 'KEGG Pathway Enrichment', paste0(title, ' AJ vs EF10'), n=n, paletheme = paletheme)
  ggsave(paste0('analysis/', title, '_kegg.png'), plot = kegg_barplot, height = 7, width = 7)
  
  # reactome
  reactome_enrich <- enrichPathway(gene = entrezid, 
                                   pAdjustMethod = "BH", qvalueCutoff = 0.05)
  reactome_barplot = enrich_barplot(reactome_enrich, 'Enrich Pathway Enrichment', 
                                    paste0(title, ' AJ vs EF10'), n=n, paletheme = paletheme)
  ggsave(paste0('analysis/', title, '_reactome.png'), plot = reactome_barplot, height = 7, width = 7)
  
  # disease ontology
  do_enrich <- enrichDO(gene = entrezid, pAdjustMethod = "BH", qvalueCutoff = 0.05)
  do_barplot = enrich_barplot(do_enrich, 'Disease Ontology', 
                              paste0(title, ' AJ vs EF10'), n=n, paletheme = paletheme)
  ggsave(paste0('analysis/', title, '_do.png'), plot = do_barplot, height = 7, width = 7)
  
  # gene ontology biological processes
  go_bp_enrich <- enrichGO(gene = entrezid, OrgDb = org.Hs.eg.db, 
                           ont = "BP", pAdjustMethod = "BH", qvalueCutoff = 0.05, )
  go_bp_barplot = enrich_barplot(go_bp_enrich, 'Gene Ontology : Biological Processes', 
                                 paste0(title, ' AJ vs EF10'), n=n, paletheme = paletheme)
  ggsave(paste0('analysis/', title, '_go_bp.png'), plot = go_bp_barplot, height = 7, width = 7)
  # gene ontology molecular functions
  go_mf_enrich <- enrichGO(gene = entrezid, OrgDb = org.Hs.eg.db, 
                           ont = "MF", pAdjustMethod = "BH", qvalueCutoff = 0.05)
  go_mf_barplot = enrich_barplot(go_mf_enrich, 'Gene Ontology : Molecular Functions', 
                                 paste0(title, ' AJ vs EF10'), n=n, paletheme = paletheme)
  ggsave(paste0('analysis/', title, '_go_mf.png'), plot = go_mf_barplot, height = 7, width = 7)
  # gene ontology cellular compartment
  go_cc_enrich <- enrichGO(gene = entrezid, OrgDb = org.Hs.eg.db, 
                           ont = "CC", pAdjustMethod = "BH", qvalueCutoff = 0.05)
  go_cc_barplot = enrich_barplot(go_cc_enrich, 'Gene Ontology : Cellular Compartment', 
                                 paste0(title, ' AJ vs EF10'), n=n, paletheme = paletheme)
  ggsave(paste0('analysis/', title, '_go_cc.png'), plot = go_cc_barplot, height = 7, width = 7)
  
  #hallmark
  hallmark_sets <- msigdbr(species = "Homo sapiens", category = "H")
  hallmark_sets_list <- split(hallmark_sets$gene_symbol, hallmark_sets$gs_name)
  term2gene_df <- data.frame(
    gs_name = rep(names(hallmark_sets_list), sapply(hallmark_sets_list, length)),
    gene_symbol = unlist(hallmark_sets_list)
  )
  symbol = mapIds(org.Hs.eg.db, as.character(entrezid), "SYMBOL", "ENTREZID", multiVals = 'first')
  hallmark_enrich <- enricher(gene = symbol, TERM2GENE = term2gene_df, 
                              pAdjustMethod = "BH", qvalueCutoff = 0.05)%>%
    mutate(Description = gsub("_", " ", Description))
  print(hallmark_enrich)
  hallmark_barplot = enrich_barplot(hallmark_enrich, 'Hallmark', 
                                    paste0(title, ' AJ vs EF10'), n=n, paletheme = paletheme)
  ggsave(paste0('analysis/', title, '_hallmark.png'), plot = hallmark_barplot, height = 7, width = 7)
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
    ggCyberPunk::theme_cyberpunk(legend.position = "right") +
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
print("FUNCTIONS LOADED")
