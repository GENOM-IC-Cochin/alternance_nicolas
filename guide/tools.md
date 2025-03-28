---
bibliography: [references.bib]
csl: briefings-in-bioinformatics.csl
---




## Tools

fastp 0.23.4
FastQC v0.12.1
bedtools v2.30.0
samtools 1.19 - Using htslib 1.19 - Copyright (C) 2023 Genome Research Ltd.
openjdk 17.0.6-ea 2023-01-17 LTS - OpenJDK Runtime Environment (Red_Hat-17.0.6.0.9-0.3.ea.el8) (build 17.0.6-ea+9-LTS) - OpenJDK 64-Bit Server VM (Red_Hat-17.0.6.0.9-0.3.ea.el8) (build 17.0.6-ea+9-LTS, mixed mode, sharing)


"After long reads are generated from the PacBio, we assemble them using the Falcon algorithm followed by error correction using Quiver. "
PacBio
Falcon
Quiver

**For compression**

- bzip2 is a good compromise between speed and compression, but isn't the most efficient. Use pbzip2 to paralellize.
- gzip is fast but compresses less than its counterparts but it is implemented in many softwares (for example fastp can take in fastq.gz but not fastq.bzip2 or fastq.xz). pigz to multithread.
- xz is slow but compresses very well. xz has parallel compression. Before it was implemented, there was pxz but now it is old, not maintained or pixz, more maintained but the only advantage is parallel decompression. xz has a good parallel compression.
- zip for results for good compatibility or windows users.

For the fastq use gzip because of the speed and the compatibility with all the softwares like fastp, fastqc, bowtie2
For the sam, we could delete them but instead use xz. And delete them at the end of the project, keeping only the fully processed bam.
The bam are already compressed and the bed are small enough that it isn't really necessary to compress them. The cram file format is new and efficient, but not supported enough to be used here.

**Fastq Quality Control**
Criteria - Good github maintenance, good QC stat, good speed

- fastQC - well maintained, good stats, good speed, https://github.com/s-andrews/FastQC, see how they calculate duplication @NewWayLook @WhatDoesSequence @RevisitingFastQCRead

- falco - well maintained, https://github.com/smithlabcode/falco
- HTSeq - maintained, htseq-count good to count number of reads for each feature (peak) https://github.com/htseq/htseq
- SolexaQA - maintained, https://solexaqa.sourceforge.net/ 
- Samstat - recently updated https://github.com/TimoLassmann/samstat
- fastqc-rs - well maintained fastQC equivalent in rust https://github.com/fastqc-rs/fastqc-rs

- kraken2 - maintained but not really for QC. https://github.com/DerrickWood/kraken2/blob/master/docs/MANUAL.markdown
- fastqp - not maintained https://github.com/mdshw5/fastqp
- ea-utils - not maintained https://github.com/ExpressionAnalysis/ea-utils
- FaQCs - not maintained https://github.com/LANL-Bioinformatics/FaQCs
- quack - not maintained https://github.com/IGBB/quack
- AfterQC - deprecated now it is fastp
- NGSQC - not maintained https://github.com/mjain-lab/NGSQCToolkit
- fastqcr - not maintained https://github.com/kassambara/fastqcr
- kb_fastqc - not maintained https://github.com/samseaver/kb_fastqc

**Read trimming and filtering**
Criteria - Good github maintenance, polyvalence, good speed

- fastp @chenFastpUltrafastAllinone2018b https://github.com/OpenGene/fastp, apparently faster than trimmomatic and cutadapt, see how they calculate duplication 
- trimmomatic https://github.com/usadellab/Trimmomatic
- cutadapt https://github.com/marcelm/cutadapt/

- SOAPnuke https://github.com/BGI-flexlab/SOAPnuke
- alientrimmer https://gitlab.pasteur.fr/GIPhy/AlienTrimmer
- trim galore wrapper of cutadapt and fastqc https://github.com/FelixKrueger/TrimGalore

- BBTools including bbduk not maitained https://jgi.doe.gov/data-and-tools/software-tools/bbtools/
- skewer not maintained https://github.com/relipmoc/skewer

We use fastp to remove low quality reads, cut excess adapter (due to small reads), and cut the ChIP-seq size to 59, to have the same read length for all files.
Before and after, we test the quality with fastQC.

**Contamination verification**
This can be done by simply adding chromosomes for the suspected contaminants to the reference genome used for the mapping.
Or tools can be used, that will perform a simpler mapping to detect usual contaminants.

[fastQ-Screen](https://www.bioinformatics.babraham.ac.uk/projects/fastq_screen/) is an [open-source](https://github.com/StevenWingett/FastQ-Screen) Perl tool that is efficient (uses Bowtie, Bowtie2, or BWA), popular and up-to-date.


**mapping/alignement**
Criteria - Good github maintenance, age and last release, parametrable, good speed, good doc, for DNA-seq

- bowtie2, up-to-date, 2015-2024
- BWA, up-to-date, 2011-2024
- HISAT2, up-to-date, 2015-2020 (rare releases on github), but mostly for RNA-seq 

- mrsFAST, not maintained, 2012-2020
- smalt, not maintained, 
- mosaik, not maintained, 2011-2014
- Novoalign, no github
- BBMap, not maintained on github, 2016-2021
- SOAP2, not maintained
- DNAStar, closed source
- Segemehl, closed source

We use [bowtie2](https://github.com/BenLangmead/bowtie2) for speed

An alternative for simple DNA read alignement would be [BWA](https://github.com/lh3/bwa), but it is approximately [equivalent in robustness and bowtie2 uses less ressources to run](https://pmc.ncbi.nlm.nih.gov/articles/PMC5834436/). 

**bam cleaning**
Criteria - Good github maintenance, good speed, remove duplicates and low-quality reads or bad alignments

We use grep on the SAM to remove unwanted chromosomes.

- Picard doesn't parallelise, (samtool dev saying picard is better because it takes into account more situations)
- Samtools can paralellize so it is much faster

No solution for when paired reads are on different chromosomes ?

**QC Bam**

Fingerprinting from [deeptools]{https://github.com/deeptools/deepTools}. Interpret
other deeptools ?
picard ?
bedops ? bedtools ?
Samtools stats with multiqc, along with plot-bamstats. 

[bamQC](https://github.com/jianhong/ATACseqQC/blob/devel/R/bamQC.R) from the well-maintained [ATACseqQC]{https://github.com/jianhong/ATACseqQC} calculates the [NRF, PBC1 and PBC2](https://www.encodeproject.org/data-standards/terms/#library).

fragSizeDist, also from ATACseqQC, to calculate the fragment size distribution, very useful in CUT&Tag, CUT&RUN, and ATAC-seq (nucleosomes).

[phantompeakqualtools](https://www.encodeproject.org/software/phantompeakqualtools/) is old and not maintained, but still used sometimes.



**Peak-calling**

Macs3 is well-maintained, with a good documentation, very present in litterature and as efficient as it is versatile. [Epic2](https://github.com/biocore-ntnu/epic2) is an implementation of [Sicer](https://pmc.ncbi.nlm.nih.gov/articles/PMC4152844/) that has given us good results when combined with macs3. Same goes for [Sicer2](https://github.com/zanglab/SICER2), with very similar results to epic2.

- [gopeaks](https://github.com/maxsonBraunLab/gopeaks) @yasharGoPeaksHistoneModification2022, not regularly maintained but could be stable ad working.

- [SEACR](https://github.com/FredHutch/SEACR) @meersPeakCallingSparse2019, with a [website](https://seacr.fredhutch.org/) from a big institute. Not modified regularly but could be stable and functionning
- [LanceOtron](https://github.com/LHentges/LanceOtron) @hentgesLanceOtronDeepLearning2022 AI peak-caller. Not regularly maintained but not abandoned, and has a [website](https://lanceotron.molbiol.ox.ac.uk/).

- [FindPeak](https://vancouvershortr.sourceforge.net/) Not maintained
- HEpeak @https://pubmed.ncbi.nlm.nih.gov/25917296/, not open source

**QC Bam/Bed**
ChIP-QC
alternatives

**Differential analysis**
[Diffbind](https://bioconductor.org/packages/devel/bioc/html/DiffBind.html) is very efficient and polyvalent @ederComprehensiveAssessmentDifferential2022 @steinhauserComprehensiveComparisonTools2016 and its creators, Rory Stark, is very present on [biostars](biostars.org) to answer user's questions.

**Annotation**
ChIPseeker > ChIPpeakanno ?
HOMER...

**Pipeline**
[Snakemake](https://snakemake.readthedocs.io/en/stable/)

[BioQueue](https://academic.oup.com/bioinformatics/article/33/20/3286/3870464)

[NextFlow](https://www.nextflow.io/)

[Common Workflow Language (CWL)](https://github.com/common-workflow-language/)

[Ginko Bioworks](https://www.ginkgo.bio/resources/blog/ngs-data-pipeline-part-1) is more adapted for many short calculations rather than a few big calculations, so it is less interesting for this pipeline @WhyAreBioinformatics.

## Bibliography
https://github.com/RipollJ/awesome-bioinfo-tools
