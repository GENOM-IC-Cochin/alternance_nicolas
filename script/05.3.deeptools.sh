source config.sh
cd $work_dir/BAM

echo broad
listchip=($(ls *.bam | grep -E "H3K9me3|H4K20me3|H3K27me3"))
plotFingerprint -b ${listchip[*]} -plot deeptools/fingerprint_broad.png -p $cores --smartLabels -T broad

echo KO
list=($(ls KO*.bam))
plotFingerprint -b ${list[*]} -plot deeptools/fingerprint_KO.png -p $cores --smartLabels -T KO

echo WT
list=($(ls WT*.bam))
plotFingerprint -b ${list[*]} -plot deeptools/fingerprint_WT.png -p $cores --smartLabels -T WT

echo JOB DONE deeptools fingerprint