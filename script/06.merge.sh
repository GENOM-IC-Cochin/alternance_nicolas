source config.sh
cd $work_dir/BED/macs3
listbed=($(ls *_peaks* | grep -E "\.narrowPeak$|\.broadPeak$"))
len=${#listbed[*]}

for i in $(seq 0 1 $(($len-1)));
do  
    macs3=${listbed[$i]}
    epic2=../epic2/${macs3/_peaks.narrowPeak/.narrowPeak}
    epic2=${epic2/_peaks.broadPeak/.bed}

    merge=../merged/${macs3/_peaks.narrowPeak/.narrowPeak}
    merge=${merge/_peaks.broadPeak/.broadPeak}

    final=../${macs3/_peaks.narrowPeak/.narrowPeak}
    final=${final/_peaks.broadPeak/.broadPeak}

    echo merging $macs3 and $epic2
    bedtools intersect -wa -a $macs3 -b $epic2 > $merge
    echo sort $merge
    sort -k 1,1 -k2,2n $merge > $final
done

echo JOB DONE $(date)