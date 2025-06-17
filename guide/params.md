---
bibliography: [references.bib]
csl: briefings-in-bioinformatics.csl
---

Briefings in Bioinformatics [@CallpeakMACS3301]

# Parameters

## Bowtie2 Mapping Parameters
For [bowtie2](https://bowtie-bio.sourceforge.net/bowtie2/manual.shtml), we use "--trim3 1" to remove the last nucleotide since it has a lower quality (due to each quality being recalculated with the next nucleotide). [Fastp](https://open.bioqueue.org/home/knowledge/showKnowledge/sig/fastp) can do it too on the fastq with "--trim_tail1 1".
To be very precise, we can add "--very-sensitive" (-D 15  -R 2 -N 0 -L 20 -i S,1,0.75) combined with -N 1, but that also makes it slower. "--no-unal" makes it ignore failed records.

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

We could also use the genome from the [Human Genome Project](https://www.genome.gov/human-genome-project) but since it is the ancestor of the GRC release, it is more interesting to use the latest GRC38/hg38 @nurkCompleteSequenceHuman2022.

We could use the genome from the [Human Pangenome Reference Consortium](https://humanpangenome.org/#) ([hpp_pangenome_resources github](https://github.com/human-pangenomics/hpp_pangenome_resources) > [HPRC Assembly GitHub repository](https://github.com/human-pangenomics/HPP_Year1_Assemblies)) to get the [maternal](https://s3-us-west-2.amazonaws.com/human-pangenomics/working/HPRC/HG00438/assemblies/year1_f1_assembly_v2_genbank/HG00438.maternal.f1_assembly_v2_genbank.fa.gz) or [paternal](https://s3-us-west-2.amazonaws.com/human-pangenomics/working/HPRC/HG00438/assemblies/year1_f1_assembly_v2_genbank/HG00438.paternal.f1_assembly_v2_genbank.fa.gz) genome fasta file.

## Macs3 Peak-calling Parameters

For the peak-calling, there are two factors to take into account: 
First the width of the peaks (narrow or broad). 
For narrow peaks, don't use the broad flag. For broad peaks, use --nomodel and either add an input or --nolambda if there isn't one @fengUsingMACSIdentify2011. --broad will output a broadPeak and gappedPeak instead of narrowPeak and the broadPeak gives a better result for broad marks (the gappedPeak gives the nested peak structure, which cannot be exploited by diffbind) @DiffbindMacs2Output. Some histones have very long peaks, like H3K27me3 or H4K20me3, and might require a different --broad-cutoff flag. 

Second the height, strength of the peaks, adjusted with the q-value. A q-value too high will add many false positive, parasitic peaks, and a q-value too low will miss some true positives, adding false negatives.

ChIP-seq broad: -q 0.01 --broad --nomodel @CallpeakMACS330. More stringent q-value to remove the noise.\
ChIP-seq narrow: -q 0.05 @CallpeakMACS3301. Less noise in narrow, so default q-value.\
CUT&Tag broad: -q 0.05 --broad --nomodel. No noise in CUT&Tag, so less stringent so as to not cut the peaks. Maybe even 0.1 for very broad and weak marks. \
CUT&Tag narrow: -q 0.05. No noise in CUT&Tag, so less stringent. \
CUT&RUN broad: -q 0.05 --broad --nomodel. No noise in CUT&RUN, so less stringent so as to not cut the peaks. But not so much as going to 0.1.\
CUT&RUN narrow: -q 0.05 No noise in CUT&Tag, so less stringent. \
ATAC-seq: 


--extsize [fraglength] -c input or --nolambda -f BAMPE
For macs3, ideally the estimated fragment size (that can be found in fastQC or fastp results) is given with --extsize.

---------------------------------------------------------------------

ChIP-seq broad(ORC1): -q 0.05 --broad @masORC1BindsCistranscribed2023 @kirsteinHumanORCMCM2021 -> weak peaks so higher q-value ?
ChIP-seq ORC1: -q 0.05 @tianIntegrativeAnalysisDNA2024 

This will depend on the type of method (CUT&Tag or ChIP-seq), and the mark studied. 
In CUT&Tag, there are less reads because the method is more sensitive. Therefore it is better to have a less stringent, higher q-value. Inversely, in ChIP-seq, there are more reads and a more stringent q-value is necessary to remove artefacts. 
For the marks, a stronger mark that works well with the method can have a more stringent, lower q-value, whereas a weaker mark will need a less stringent, higher, q-value to be detected. Alternatively, the noise can determine the q-value threshold. A sample with more noise needs a more stringent q-value to take out all the artefacts.
In ChIP-seq, broad marks are slightly smaller than narrow, but they have a lot more artefact. Therefore it is better to have a more stringent (lower) q-value to remove the noise.
But in CUT&Tag, even with broad marks there isn't a lot of noise, so we can focus on the fact that the broad peaks are slightly smaller, so a higher, less stringent q-value is possible to capture these broad peaks that are slightly less pronounced. 

---

ChIP-seq

The official Macs3 doc suggests a qvalue of 0.01 for broad marks and 0.05 for narrow marks @CallpeakMACS3301.

"When applying MACS to ChIP-Seq data with broad peaks, two advanced parameters should be set properly. First, such data increase the difficulty to build robust shifting size model, therefore it is recommended to skip the model building step by setting --nomodel in the command line. Second, the estimation of dynamic background works well for histone modification ChIP-Seq data with control. However, if no control data is available for ChIP-Seq data with broad peaks, the local background estimation should be skipped via setting --nolambda in the command line." 
Hence, for broad peaks, use --nomodel and either an input or --nolambda without input @fengUsingMACSIdentify2011.

Other usage examples: 

broad ORC1: callpeak -g hs -B -q 0.05 --fe-cutoff 1.5 –broad @masORC1BindsCistranscribed2023

broad ORC1: Default settings (-q 0.05), --broad @kirsteinHumanORCMCM2021

narrow ORC1: --nomodel –extsize 150 -g hs -B –SPMR -q 0.05 –keep-dup 1 @tianIntegrativeAnalysisDNA2024

broad H4K20me3: SICER (v1.1) [87] using a redundancy threshold of 1, window size of 200 bp, fragment size of 150, effective genome fraction of 0.75, gap size of 200, and R of 0.01. @nelsonMappingH4K20me3Chromatin2016

H3K9me3: P value cutoff=0.05 @suiChIPseqAnalysisHistone2013

----

Broad macs3: q-value=0.01 @CallpeakMACS3301, --model, input or --nolambda @fengUsingMACSIdentify2011, -f BAM (single-end) or BAMPE (pair-end), --broad will output a broadPeak and gappedPeak instead of narrowPeak and the broadPeak gives a better result for broad marks (the gappedPeak gives the nested peak structure, which cannot be exploited by diffbind) @DiffbindMacs2Output

Narrow macs3: q-value=0.05 @CallpeakMACS3301, input or --nolambda @fengUsingMACSIdentify2011, -f BAM (single-end) or BAMPE (pair-end)

CUT&Tag

"On the basis of precision and recall analysis, optimum SEACR H3K27ac peaks were called using the stringent setting and a threshold of 0.01. For MACS2, H3K27ac narrow peaks were called with local lambda deactivated and a q-value of 1×10-5. As a broader histone mark, H3K27me3 peaks were called with the same settings, but using the broad flag in MACS2, or by increasing the SEACR threshold to 0.1." @huCUTampTagRecoversHalf2022. -> 2022 and not yet peer-reviewed
So with macs3, for broad and narrow, use q-value=e-5 and for broad add the broad flag?

broad: -q 0.1 https://yezhengstat.github.io/CUTTag_tutorial/ but keep-dups so no

ORC1 macs2 q-value 0.05 @zhangNFIBFacilitatesReplication2023

broad: -q 0.05 --broad https://www.cell.com/molecular-cell/fulltext/S1097-2765(23)00515-4 

-------------------------------------------------------------------------

## Blacklist

For ChIP-seq and ATAC-seq @yanReadsInsightHitchhikers2020, the [ENCODE blacklist](https://github.com/Boyle-Lab/Blacklist/raw/refs/heads/master/lists/hg38-blacklist.v2.bed.gz) can be used @amemiyaENCODEBlacklistIdentification2019.

For CUT&Tag, the method is recent (2019 @kaya-okurCUTTagEfficientEpigenomic2019) and there is not yet a blacklist of regions specific for it. We thus use the same as the one for the ChIP-seq.

For CUT&RUN (2017 @skeneEfficientTargetedNuclease2017), the [problematic regions](https://static-content.springer.com/esm/art%3A10.1186%2Fs13059-023-03027-3/MediaObjects/13059_2023_3027_MOESM2_ESM.xlsx) have been identified @nordinCUTRUNSuspectList2023. They are unfortunately in xlsx format; it would be best to export them to a simple tab separated table, the bed format. 

## DA
normalization
contrast (design) -> How a block works

## Annotation
Promoter distance chipseeker
Symbol or ID, which database ?

# Bibliography