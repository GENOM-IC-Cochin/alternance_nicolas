echo START merge bed
work_dir=/datas/PROJETS/2020/NGS20-001-chip3/BED
cd $work_dir/macs3
listbed=($(ls *_peaks* | grep -E "\.narrowPeak$|\.broadPeak$"))
len=${#listbed[*]}

mkdir $work_dir/merged

for i in $(seq 0 1 $(($len-1)));
do  
    macs2=${listbed[$i]}
    epic2=$work_dir/epic2/${macs2/_peaks.narrowPeak/.bed}
    epic2=${epic2/_peaks.broadPeak/.bed}
    merge=$work_dir/merged/${macs2/_peaks.narrowPeak/.bed}
    merge=${merge/_peaks.broadPeak/.bed}
    final=$work_dir/${macs2/_peaks.narrowPeak/.bed}
    final=${final/_peaks.broadPeak/.bed}
    echo merging $macs2
    echo and $epic2
    bedtools intersect -wa -a $macs2 -b $epic2 > $merge
    echo sort $merge
    sort -k 1,1 -k2,2n $merge > $final
done

echo JOB DONE $(date)