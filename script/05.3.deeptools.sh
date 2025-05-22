source ./config.sh
cd $work_dir/BAM

deeptools_QC() { ## first arg is the title, the rest aare bam files
    local title="$1"
    shift 1
    local list="$@" ## the list, all the bam files
    echo title=$title
    echo bam files: ${list[*]}; echo

    echo fingerprint
    plotFingerprint -b ${list[*]} -plot deeptools/fingerprint_$title.png -p $cores --smartLabels -T $title

    echo plotCoverage
    plotCoverage -b ${list[*]} -o deeptools/coverage_$title.png 
}

deeptools_QC_all() { ## first arg is the title, the rest are bam files
    local title="$1"
    shift 1
    local list="$@" 
    echo title=$title
    echo bam files: ${list[*]}; echo

    echo bamPEFragmentSize
    bamPEFragmentSize -b ${list[*]} -o deeptools/bamPEhist_$title.png
    echo multiBamSummary
    multiBamSummary bins --bamfiles ${list[*]} -o deeptools/$title.npz # necessary for PCA and Corr
    echo PCA
    plotPCA -in deeptools/$title.npz -o deeptools/pca_$title.png
    echo plotCorrelation heatmap
    plotCorrelation -in deeptools/$title.npz -c spearman -p heatmap -o deeptools/corr_heatmap_$title.png
}

list=($(ls KO*.bam))
deeptools_QC KO ${list[*]}

list=($(ls WT*.bam))
deeptools_QC WT ${list[*]}

list=($(ls *.bam))
deeptools_QC_all all ${list[*]}

echo JOB DONE deeptools