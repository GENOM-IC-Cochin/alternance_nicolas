---
bibliography: [references.bib]
csl: briefings-in-bioinformatics.csl
---

## Pipeline explanation

**For compression**
bzip2 is a good compromise between speed and compression, but isn't the most efficient.
gzip is fast but compresses less than its counterparts but it is implemented in many softwares (for example fastp can take in fastq.gz but not fastq.bzip2 or fastq.xz). pigz to multithread.
xz is slow but compresses very well. xz has parallel compression. Before it was implemented, there was pxz but now it is old, not maintained or pixz, more maintained but the only advantage is parallel decompression. Use xz.
zip ?

For the fastq use gzip because of the speed and the compatibility with all the softwares like fastp, fastqc, bowtie2
For the sam, instead of deleting them use xz. And maybe delete them at the end of the project, keeping only the fully processed bam.
The bam are already compressed and the bed are small enough that it isn't really necessary to compress them. The cram file format is new and efficient, but not supported enough to be used here.

**Fastq Quality Control**
QC - Good github maintenance, good QC stat, good speed
fastQC - well maintained, good stats, good speed, https://github.com/s-andrews/FastQC
falco - well maintained, https://github.com/smithlabcode/falco
HTSeq - maintained, htseq-count good to count number of reads for each feature (peak) https://github.com/htseq/htseq
SolexaQA - maintained, https://solexaqa.sourceforge.net/ 
Samstat - recently updated https://github.com/TimoLassmann/samstat
fastqc-rs - well maintained fastQC equivalent in rust https://github.com/fastqc-rs/fastqc-rs

kraken2 - maintained but not really for QC. https://github.com/DerrickWood/kraken2/blob/master/docs/MANUAL.markdown
fastqp - not maintained https://github.com/mdshw5/fastqp
ea-utils - not maintained https://github.com/ExpressionAnalysis/ea-utils
FaQCs - not maintained https://github.com/LANL-Bioinformatics/FaQCs
quack - not maintained https://github.com/IGBB/quack
AfterQC - deprecated now it is fastp
NGSQC - not maintained https://github.com/mjain-lab/NGSQCToolkit
fastqcr - not maintained https://github.com/kassambara/fastqcr
kb_fastqc - not maintained https://github.com/samseaver/kb_fastqc

Read trimming and filtering

fastp https://github.com/OpenGene/fastp 
trimmomatic https://github.com/usadellab/Trimmomatic
cutadapt very well maintained https://github.com/marcelm/cutadapt/

BBTools including bbduk https://jgi.doe.gov/data-and-tools/software-tools/bbtools/

SOAPnuke not maintained https://github.com/BGI-flexlab/SOAPnuke
alientrimmer not maintained https://gitlab.pasteur.fr/GIPhy/AlienTrimmer
trim galore wrapper of cutadapt and fastqc https://github.com/FelixKrueger/TrimGalore
skewer not maintained https://github.com/relipmoc/skewer

We use fastp to remove low quality reads, cut excess adapter (due to small reads), and cut the ChIP-seq size to 59, to have the same read length for all files.
Before and after, we test the quality with fastQC.

**Check contamination**
https://www.bioinformatics.babraham.ac.uk/projects/fastq_screen/
https://github.com/jenniferlu717/KrakenTools/

**mapping/alignement**
We use GRCh38 (hg38). We have two conditions EF10 and AJ, both are female so we remove the chrY. We know our disease isn't linked to mitochondria so we remove chrM. We remove it from the genome fasta file, then we use bowtie-build to be able to use it with bowtie2. We shouldn't find any sequence from chrY and M so we can safely not map them. 

We use [bowtie2](https://github.com/BenLangmead/bowtie2) and remove the last base that has a lower quality. 

An alternative for simple DNA read alignement would be [BWA](https://github.com/lh3/bwa), but it is approximately [equivalent in robustness and bowtie2 uses less ressources to run](https://pmc.ncbi.nlm.nih.gov/articles/PMC5834436/). It seems also slightly better maintained. 

**bam cleaning**
The random contigs are important as decoys; they are mostly repeated sequences that are part of a chromosomes without precise coordinates. Hence we want to identify these ambiguous sequences and then remove them.
The alt contigs are alternative slighly different sequences, they are not well supported by other software, like many R packages, and with ChIP-seq we aren't interested in very precise mutations, so we remove them. We could map without them.
The fix and novel sequences are sequences that, in order, will be removed, or added, in later versions. Again, they are not well supported and we can just rely on the primary assembly. 

We remove all these with cat and grep instead of samtools view, since the first will remove both reads of a pair if one is on a alt, whereas the second will only remove the one that is on the alt, and keep the other part of the pair.  

We also remove the blacklisted regions with bedtools.

bam instead of sam or cram

duplicates -> picard doesn't parallelise, see samtool dev saying picard is better, samtools can paralellise so faster, don't rmdup is deprecated, use mardkup with -r but before fixmate -> alternate sort, than index for later tasks (like bamQC)
optical dups vs pcr dups, take into account the pair-end

**QC Bam**

Fingerprinting from [deeptools]{https://github.com/deeptools/deepTools}. Interpret
other deeptools ?
picard ?
bedops ? bedtools ?
Samtools stats with multiqc, along with plot-bamstats. 

[bamQC](https://github.com/jianhong/ATACseqQC/blob/devel/R/bamQC.R) from the well-maintained [ATACseqQC]{https://github.com/jianhong/ATACseqQC} calculates the [NRF, PBC1 and PBC2](https://www.encodeproject.org/data-standards/terms/#library).
The non-redundant fraction (NRF) is the "Number of distinct uniquely mapping reads (i.e. after removing duplicates) / Total number of reads". It is a good metric for estimating how many duplicates there are.
https://www.basepairtech.com/knowledge-center/chip-seq-analysis-tutorial/ -> rmdup then NRF
https://www.biostars.org/p/9558965/ -> NRF then rmdup
https://bmcbioinformatics.biomedcentral.com/articles/10.1186/s12859-016-1274-4

The PCR Bottleneck Coefficient 1 (PBC1) is the 

RSC and NSC

https://genome.ucsc.edu/ENCODE/qualityMetrics.html#chipSeq
https://www.htslib.org/algorithms/duplicate.html
https://github.com/nf-core/chipseq

**Peak-calling**
principle peak calling
We use the peaks generated by macs3 that intersect with the ones found by epic2. 

Indeed, we found that the results on predictable histone marks are better by combining this way. 
Using the combination of different peak-calling system has been shown to improve peak detection: https://bmcgenomics.biomedcentral.com/articles/10.1186/1471-2164-13-S8-S12.

We keep the macs3 peaks because they have a variable size that adapts to the enrichment, whereas epic2 has a fixed size. We combine with bedtools intersect -wa (write file a, macs3).

Macs3 is well-maintained, with a good documentation, very present in litterature and as efficient as it is versatile. [Epic2](https://github.com/biocore-ntnu/epic2) is an implementation of [Sicer](https://pmc.ncbi.nlm.nih.gov/articles/PMC4152844/) that has given us good results when combined with macs3. Same goes for [Sicer2](https://github.com/zanglab/SICER2), with very similar results to epic2.

Between epic2 and sicer2, since the results are almost the same, we only rely on the ease of use, speed and github maintenance.
Both are easy to use, but sicer2 needs intermediate .bed files for the reads that need to be deleted afterwards (unless given read bed files directly), and the output name may not be chosen. Both aren't actively maintained and have equivalent speed. We use epic2.

There is a technique that could improve the reliability of the peaks, that consists of peak-calling normally and with only a fraction of the peaks,



**QC Bam/Bed**
ChIP-QC
alternatives

FrIP/RIP -> explain + diff histones
SSD

**Differential analysis**
Diffbind seems best -> article
We don't have Hi-C so only genes
pygenometracks?

**Annotation**
ChIPseeker > ChIPpeakanno ?
HOMER...

**Pipeline**
[Snakemake](https://snakemake.readthedocs.io/en/stable/)

[BioQueue](https://academic.oup.com/bioinformatics/article/33/20/3286/3870464)

[NextFlow](https://www.nextflow.io/)

[Common Workflow Language (CWL)](https://github.com/common-workflow-language/)

[Ginko Bioworks](https://www.ginkgo.bio/resources/blog/ngs-data-pipeline-part-1) is more adapted for many short calculations rather than a few big calculations, so it is less interesting for this pipeline @WhyAreBioinformatics.

