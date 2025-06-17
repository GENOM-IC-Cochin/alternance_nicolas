source ./config.sh
cd $work_dir/BAM

for bam in *.bam; do
    bamCoverage -b $bam -o bigwig/${bam/.bam/.bw} --normalizeUsing RPGC \
    --extendReads \
    --effectiveGenomeSize 2913022398 # value for hg38 : https://deeptools.readthedocs.io/en/latest/content/feature/effectiveGenomeSize.html
done

mkdir bigwig
cd bigwig
mkdir deeptools
list=($(ls *.bw))
title=bigwig_tcell
echo multiBigwigSummary
multiBigwigSummary bins --bwfiles ${list[*]} -o deeptools/$title.npz # necessary for PCA and Corr
echo PCA
plotPCA -in deeptools/$title.npz -o deeptools/pca_$title.png
echo plotCorrelation heatmap
plotCorrelation -in deeptools/$title.npz -c spearman -p heatmap -o deeptools/corr_heatmap_$title.png