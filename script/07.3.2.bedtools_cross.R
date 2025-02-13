## 8787
library(dplyr)
library(stringr)
source('compare_module.R')
multiinter_raw <- read.table("/datas/PROJETS/2020/NGS20-001-chip3/BED/multiinterbed.dat", header = T)

## add columns mark, method, condition, rep, sampleid
col_bed <- colnames(multiinter_raw)%>%
  str_subset(.,"\\.bed")

#mark
multiinter <- multiinter_raw%>%
  mutate(mark=vec_int_info(num))

## Separate into EF10 and AJ
col_AJ <- multiinter%>%
  colnames()%>% 
  str_subset(., '_AJ_')
col_EF10 <- multiinter%>%
  colnames()%>% 
  str_subset(., '_EF10_')
AJinter <- multiinter%>%
  select(1:5, col_AJ)
EF10inter <- multiinter%>%
  select(1:5, col_EF10)



## add annotations to filter
AJanno <- add_anno(AJinter[1:3])
EF10anno <- add_anno(EF10inter[1:3])

AJfull <- merge(AJanno, AJinter, by.x=c("seqnames", "start", "end"), by.y=c("chrom","start","end"))
EF10full <- merge(EF10anno, EF10inter, by.x=c("seqnames", "start", "end"), by.y=c("chrom","start","end"))
## remove annotations of the gaps (width>3000 and num==0) and the intergenic
AJfilt <- AJfull%>%
  filter(!(num==0 & width>3000))%>%
  filter(simpleanno != "Distal Intergenic")
EF10filt <- EF10full%>%
  filter(!(num==0 & width>3000))%>%
  filter(simpleanno != "Distal Intergenic")


## DEV23-003 RNA-seq AJ EF10 get genes and compare -> see maximum num that is on it
# import RNA-seq data
dfrna <- read.csv("/datas/PROJETS/2023/NGS23-005/NGS23-005_Yremoved_analysis/Analyses_supervisees/AJ_vs_EF10/NGS23-005_Yremoved_analysis_1_deseq2_results_contrast_AJ_vs_EF10.tsv", 
                    sep = ';', header = T)
# add the rna gene information to the df
AJrna <- AJfilt%>%
  filter(symbol %in% dfrna$symbol)%>%
  merge(dfrna, by.x="symbol", by.y="hgnc_symbol")
EF10rna <- EF10filt%>%
  filter(symbol %in% dfrna$symbol)%>%
  merge(dfrna, by.x="symbol", by.y="hgnc_symbol")
# filter pval, 


## Compare with genes of diffbind

## Look at gene size

## Look for common combinations of marks