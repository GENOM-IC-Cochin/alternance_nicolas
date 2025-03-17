echo START sorting and removing duplicates $(date)
work_dir=/datas/PROJETS/2020/NGS20-001-chip3/MAP
cd $work_dir/SAM 
markdup_dir=$work_dir/markdup
tmp_dir=$work_dir/tmp
stats_dir=$work_dir/markdup/stats
rmdup_dir=$work_dir/rmdup

# xz -dv *.sam.xz 

listsam=($(ls *run1*.sam))
len=${#listsam[*]}

for i in $(seq 0 1 $(($len-1)));
do
	sam=${listsam[$i]}
    tmpsam=$tmp_dir/${sam/.sam/.0noalt.sam}
    tmpbam1=$tmp_dir/${sam/.sam/.1nsort.bam}
    tmpbam2=$tmp_dir/${sam/.sam/.2fix.bam}
    tmpbam3=$tmp_dir/${sam/.sam/.3csort.bam}
    bammarkdup=$markdup_dir/${sam/.sam/.markdup.bam}
    bamrmdup=$rmdup_dir/${sam/.sam/.rmdup.bam}
    stats=$stats_dir/${sam/.sam/_dup.stats}
    # if [[ -f $bamrmdup ]]; then ## if the processing on this file is done, 
    #     echo $(($i+1)) / $len : $sam already processed
    #     continue 
    # fi
	echo $(($i+1)) / $len : $sam
    echo remove the alt, fixed and random 
    cat $sam | grep -Ev "chr.{1,3}_" > $tmpsam
    echo nsort
	samtools sort -@ 24 -n $tmpsam -o $tmpbam1 ## sort by name
    echo fixmate
    samtools fixmate -@ 24 -m $tmpbam1 $tmpbam2 ## needs to be name sorted
    echo csort
    samtools sort -@ 24 $tmpbam2 -o $tmpbam3 ## sort by coordinates
    echo markdup
    samtools markdup -@ 24 $tmpbam3 $bammarkdup ## needs to be coordinate sorted and have fixmate annotations
    echo index markdup
    samtools index -@ 24 $bammarkdup ## bamQC on markdup needs the index
    echo stats
    samtools stats -@ 24 $bammarkdup > $stats ## stats with the dups marked but not removed
    echo rmdup
    samtools markdup -@ 24 -r $tmpbam3 $bamrmdup ## remove the dup with -r, samtools rmdup is deprecated and Picard is slow can't multithread

    echo deleting tmp files
    rm $tmpsam $tmpbam1 $tmpbam2 $tmpbam3
done;

echo JOB DONE sort bam $(date)