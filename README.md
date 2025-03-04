
## Software and data
All the software versions can be found in the pixi.toml. Most binaries (samtools, bedtools...) are from bioconda, and are up-to-date with their well-maintained github. Epic2 only isn't being well maintained but still works. (the bioconda is still up-to-date with the github though). 

For the reference genome, for the alignment/mapping, hg38:
http://hgdownload.cse.ucsc.edu/goldenPath/hg38/bigZips/hg38.fa.gz
We removed the chromosomes M and Y from the fasta, then used bowtie-build to build bowtie indexes (required by bowtie2).

For the blacklisted regions we used: 
Amemiya, H.M., Kundaje, A. & Boyle, A.P. The ENCODE Blacklist: Identification of Problematic Regions of the Genome. Sci Rep 9, 9354 (2019). https://doi.org/10.1038/s41598-019-45839-z
So the blacklist can be found at https://github.com/Boyle-Lab/Blacklist/tree/master/lists --> hg38-blacklist.v2.bed.gz

We used this ChIP-seq blacklist for the ChIP-seq and the CUT&Tag. The CUT&Tag probably should have its own blacklist, since CUT&RUN does, but this technique is recent and no such blacklist has been identified yet (as of 2024). Currently CUT&Tag is commonly processed without blacklist, but to avoid biais we used the ChIP-seq blacklist. 

fastp 0.23.4
FastQC v0.12.1
bedtools v2.30.0
samtools 1.19 - Using htslib 1.19 - Copyright (C) 2023 Genome Research Ltd.
openjdk 17.0.6-ea 2023-01-17 LTS - OpenJDK Runtime Environment (Red_Hat-17.0.6.0.9-0.3.ea.el8) (build 17.0.6-ea+9-LTS) - OpenJDK 64-Bit Server VM (Red_Hat-17.0.6.0.9-0.3.ea.el8) (build 17.0.6-ea+9-LTS, mixed mode, sharing)

## Useful Links
Henikoff protocol :
https://www.protocols.io/view/cut-amp-tag-direct-for-whole-cells-with-cutac-x54v9mkmzg3e/v4

https://pubmed.ncbi.nlm.nih.gov/37604829/
https://pubmed.ncbi.nlm.nih.gov/23187890/

https://www.biorxiv.org/content/10.1101/2022.03.30.486382v1.full -> q-value 10^-5

## Todo
https://www.nature.com/articles/s41467-023-40105-3
https://elifesciences.org/articles/62161#s2


## Articles to cite for the tools used
