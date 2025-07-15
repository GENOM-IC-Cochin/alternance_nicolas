An epigenetic pipeline for data treatment, quality control and analysis of ChIP-seq (Chromatin Immuno-Precipitation followed by sequencing), CUT&RUN (Cleavage under Target and Release Using Nuclease), CUT&Tag (Cleavage Under Target and Tagmentation) and ATAC-seq (Assay for Transposase-Accessible Chromatin using sequencing).

## Software and data
See tools.md for the tools used, pipeline.md for the workflow, and QC.md to understand and interpret the quality controls.

Software information can be found in epi.yml or pixi.toml.
Software versions to recreate environments can be found in conda-lock-linux-64 created with conda-lock (the env works only on linux) or in pixi.lock, created with pixi. 
Most binaries (samtools, bedtools...) are from bioconda, and are up-to-date with their well-maintained github.

## Useful Links
Henikoff protocol :
https://www.protocols.io/view/cut-amp-tag-direct-for-whole-cells-with-cutac-x54v9mkmzg3e/v4

https://pubmed.ncbi.nlm.nih.gov/37604829/
https://pubmed.ncbi.nlm.nih.gov/23187890/

https://gitlab.pasteur.fr/hub/epeak 

## Articles to cite for the tools used
