---
bibliography: [references.bib]
csl: briefings-in-bioinformatics.csl
---

## Tapestation / Bioanalyseur
ChIP-seq
CUT&RUN
CUT&Tag
ATAC-seq

## Number of reads: fastqc + multiQC
More reads are necessay for weaker and broader marks.\
ATAC-seq: 50 million reads @yanReadsInsightHitchhikers2020.\
ChIP-seq: 20-40 million reads.\
CUT&RUN: 8 million reads.\
CUT&Tag: 2-8 million reads @kaya-okurCUTTagEfficientEpigenomic2019

## GC content: fastqc + multiQC
GC content depends on the species studied, but there is also some variation inside the genome. GC-rich regions are associated with gene-rich regions @sumnerDistributionGenesChromosomes1993 @aissaniCpGIslandsGenes1991. CUT&Tag gets more DNA from open regions, which could also affect the GC content, unlike CUT&RUN and ChIP-seq @CUTRUNVsCUTTag. The type of histone mark studied can also affect GC content. For example, H3K4me3 usually has a pretty high GC content since it is very present in gene-rich regions.

## Quality scores: fastqc + multiQC
The quality scores are calculated during the sequencing. Fastp removes low-quality reads with default parameters. A high %PF indicates a high number of reads that passed the quality filter.

## Mapping rate: bowtie2
Superior to 80%, but best is superior to 95%

## Number of peaks
ATAC-seq: 150 000, or at least 100 000.

## Fragment size
In ATAC-seq: @ATACseqDataStandards
- nucleosome-free (<147)
- mononucleosome (147< mn <294)


## Duplication rate
CUT&Tag is more prone to duplication rates then CUT&RUN @ChIPseqVsCUTRUN. 
Fastp caculates duplication rate for paired-end better than fastqc @chenFastpUltrafastAllinone2018.

## Non-redundant fraction (NRF), PCR Bottlenecking Coefficient 1&2 (PBC 1&2): bamQC (R: ATACseqQC)
PBC1=M1/MDISTINCT where
    M1: number of genomic locations where exactly one read maps uniquely
    MDISTINCT: number of distinct genomic locations to which some read maps uniquely

PBC2=M1/M2 where
    M1: number of genomic locations where only one read maps uniquely
    M2: number of genomic locations where two reads map uniquely

NRF=Number of distinct uniquely mapping reads (i.e. after removing duplicates) / Total number of reads. @TermsDefinitionsENCODE @2012QualityMetrics

## fingerprinting / Lorrenz curve: deeptools
The [fingerprint](https://deeptools.readthedocs.io/en/latest/content/feature/plotFingerprint_QC_metrics.html) shows the amount of reads (y) in a certain percentage of the genome (x). @PlotFingerprintDeepTools356

## Peak shape and size

## Relative Strand Correlation (RSC=RelCC)
Positive number, higher means better quality @2012QualityMetrics.

## Normalized Strand Cross-Correlation (NSC)
>1, higher means better quality

## Standardized Standard Deviation (SSD)
Higher SSD values indicate a greater degree of signal enrichment across the genome. 

## Fold enrichment for samples with input
FE = Reads in IP / Reads in input

## Fraction of reads in peaks (FRIP): ChIPQC
The types of histones marks can affect the FRIP. Higher values indicate a better enrichment in the peaks. \ However, if there are a huge number of peaks that cover almost the whole genome without taking the reads that much into account, all the reads will be in the peaks and the frip will be high even though the enrichment isn't. 

## Heatmap

## PCA

## signal distribution

## peak profile

## Irreproducible Discovery Rate (IDR)

## Annotation to see the types of regions
