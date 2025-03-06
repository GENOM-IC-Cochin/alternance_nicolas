---
bibliography: [references.bib]
csl: briefings-in-bioinformatics.csl
---

Briefings in Bioinformatics [@CallpeakMACS3301]

# Parameters

## Bowtie2 Mapping Parameters

## Human Genome Reference
We use the latest major release of GRC38/hg38, the human genome reference from the [Genome Reference Consortium](https://www.ncbi.nlm.nih.gov/grc):

[The National Center for Biotechnology Information (NCBI)](https://www.ncbi.nlm.nih.gov/datasets/genome/GCF_000001405.38/): Here is the direct link for hg38.p12 with [URL](https://api.ncbi.nlm.nih.gov/datasets/v2/genome/accession/GCF_000001405.38/download?include_annotation_type=GENOME_FASTA&include_annotation_type=GENOME_GFF&include_annotation_type=RNA_FASTA&include_annotation_type=CDS_FASTA&include_annotation_type=PROT_FASTA&include_annotation_type=SEQUENCE_REPORT&hydrated=FULLY_HYDRATED). You'll get ncbi_dataset.zip; the fasta is in something like "ncbi_dataset/ncbi_dataset/data/GCF_000001405.38/GCF_000001405.38_GRCh38.p12_genomic.fna". 
You can also get it with [FTP](https://ftp.ncbi.nlm.nih.gov/genomes/all/GCF/000/001/405/GCF_000001405.38_GRCh38.p12/GCF_000001405.38_GRCh38.p12_genomic.fna.gz) directly. You can browse the [ftp database](https://ftp.ncbi.nlm.nih.gov/genomes/all/GCF/000/001/405/) and take the version that you want. Here we take the RefSeq (GCF) instead of the GenBank (GCA) because it has additionnal annotations. But for a simple mapping, the annotations don't change much. 

Here the genome is in higher and lower case letters, indicating respectively the high complexity regions and the repetitive, low complexity regions. [@RepeatMaskerDocumentation, @choudharyAnswerUppercaseVs2017]. This acts as a soft mask that can sometimes be used to optimize the mapping [@myersDetectingMaskingRepeats2016, @5GenerateAlignments]. But not all tools can use the soft mask; BWA, tophat, and bowtie2 can't @HowTochooseReference.

[The Wellcome Sanger Institute](https://www.sanger.ac.uk/data/genome-reference-consortium/), which redirects to NCBI.

[The McDonnell Genome Institute at Washington University](https://genome.wustl.edu/items/reference-genome-improvement/), which redirects to NCBI.

[Ensembl project](https://www.ensembl.org/info/data/ftp/index.html), a project maintained by [The European Bioinformatics Institute (EBI)](https://www.ebi.ac.uk/), which is part of the [European Molecular Biology Laboratory](https://www.embl.org/). Do not download the "rm" (removed masked) that is not adapted for mapping due to the missing sequences ("unique" sequences won't really be unique), use the "sm" (soft masked), or no mask at all. Download the primary assembly to have all the chromosomes in one gzipped fasta (Homo_sapiens.GRCh38.dna_sm.primary_assembly.fa.gz). 

There are some small differences mainly in the annotation and metadata, between Ensembl and NCBI versions. 

The two last members of the GRC are the [Zebrafish Model Organism Database](http://zfin.org/) and the [Rat Genome Database](https://rgd.mcw.edu/).

[The University of California at Santa Cruz (UCSC)](https://genome.ucsc.edu/) (not a part of the GRC) offers the download of the human reference genome from the GRC, [here](http://hgdownload.cse.ucsc.edu/goldenPath/hg38/bigZips/hg38.fa.gz) and, alternatively in [current genomes](https://hgdownload.soe.ucsc.edu/downloads.html), [here](https://hgdownload.soe.ucsc.edu/goldenPath/currentGenomes/Homo_sapiens/bigZips/hg38.fa.gz).

We could also use the genome from the [Human Genome Project](https://www.genome.gov/human-genome-project) but since it is the ancestor of the GRC release, it is more interesting to use the latest hg38 @nurkCompleteSequenceHuman2022.

We could use the genome from the [Human Pangenome Reference Consortium](https://humanpangenome.org/#) ([hpp_pangenome_resources github](https://github.com/human-pangenomics/hpp_pangenome_resources) > [HPRC Assembly GitHub repository](https://github.com/human-pangenomics/HPP_Year1_Assemblies)) to get the [maternal](https://s3-us-west-2.amazonaws.com/human-pangenomics/working/HPRC/HG00438/assemblies/year1_f1_assembly_v2_genbank/HG00438.maternal.f1_assembly_v2_genbank.fa.gz) or [paternal](https://s3-us-west-2.amazonaws.com/human-pangenomics/working/HPRC/HG00438/assemblies/year1_f1_assembly_v2_genbank/HG00438.paternal.f1_assembly_v2_genbank.fa.gz) genome fasta files.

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




## Blacklist

## DA

## Annotation

# Bibliography