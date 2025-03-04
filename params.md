---
bibliography: [references.bib]
csl: briefings-in-bioinformatics.csl
---

Briefings in Bioinformatics [@CallpeakMACS3301]

# Parameters

## Bowtie2 Mapping Parameters

## Human Genome Reference
We us the latest major release of GRC38/hg38, the human genome reference from the [Human Genome Consortium](https://www.ncbi.nlm.nih.gov/grc) 

[NCBI](https://api.ncbi.nlm.nih.gov/datasets/v2/genome/accession/GCF_000001405.38/download?include_annotation_type=GENOME_FASTA&include_annotation_type=GENOME_GFF&include_annotation_type=RNA_FASTA&include_annotation_type=CDS_FASTA&include_annotation_type=PROT_FASTA&include_annotation_type=SEQUENCE_REPORT&hydrated=FULLY_HYDRATED): [https://www.ncbi.nlm.nih.gov/datasets/genome/GCF_000001405.38/(https://www.ncbi.nlm.nih.gov/datasets/genome/GCF_000001405.38/)] from https://www.ncbi.nlm.nih.gov/datasets/genome/GCF_000001405.40/.

[Wellcome Sanger Institute](https://www.sanger.ac.uk/data/genome-reference-consortium/)



[NCBI by chromosomes](https://ftp.ncbi.nlm.nih.gov/genomes/all/GCA/000/001/405/GCA_000001405.15_GRCh38/GCA_000001405.15_GRCh38_assembly_structure/Primary_Assembly/assembled_chromosomes/FASTA/)
[UCSC](http://hgdownload.cse.ucsc.edu/goldenPath/hg38/bigZips/hg38.fa.gz)

## Macs3 Peak-calling Parameters

###  ChIP-seq

broad: qvalue=0.01 @CallpeakMACS3301

broad ORC1: callpeak -g hs -B -q 0.05 --fe-cutoff 1.5 –broad @masORC1BindsCistranscribed2023

broad ORC1: Default settings (-q 0.05), --broad @kirsteinHumanORCMCM2021

narrow ORC1: --nomodel –extsize 150 -g hs -B –SPMR -q 0.05 –keep-dup 1 @tianIntegrativeAnalysisDNA2024

broad H4K20me3: SICER (v1.1) [87] using a redundancy threshold of 1, window size of 200 bp, fragment size of 150, effective genome fraction of 0.75, gap size of 200, and R of 0.01. @nelsonMappingH4K20me3Chromatin2016

"When applying MACS to ChIP-Seq data with broad peaks, two advanced parameters should be set properly. First, such data increase the difficulty to build robust shifting size model, therefore it is recommended to skip the model building step by setting --nomodel in the command line. Second, the estimation of dynamic background works well for histone modification ChIP-Seq data with control. However, if no control data is available for ChIP-Seq data with broad peaks, the local background estimation should be skipped via setting --nolambda in the command line." 
Use --nomodel and either input or --nolambda @fengUsingMACSIdentify2011

H3K9me3: P value cutoff=0.05 @suiChIPseqAnalysisHistone2013

----

Broad macs3: q-value=0.01 @CallpeakMACS3301, --model, input or --nolambda @fengUsingMACSIdentify2011, -f BAM (single-end) or BAMPE (pair-end), --broad will output a broadPeak and gappedPeak instead of narrowPeak and the broadPeak gives a better result for broad marks (the gappedPeak gives the nested peak structure, which cannot be exploited by diffbind) @DiffbindMacs2Output

Narrow macs3: q-value=0.05 @CallpeakMACS3301, input or --nolambda @fengUsingMACSIdentify2011, -f BAM (single-end) or BAMPE (pair-end)

### CUT&Tag

broad: 

narrow: 






## DA

## Annotation

# Bibliography