### remove unwanted regions, sort, explicit the pairs, and remove the blacklist
source config.sh
cd $work_dir/SAM 
mkdir ../tmp

listsam=($(ls *run1*.sam))
len=${#listsam[*]}

for i in $(seq 0 1 $(($len-1)));
do
	sam=${listsam[$i]}
    tmpsam=../tmp/${sam/.sam/.0noalt.sam}
    tmpbam1=../tmp/${sam/.sam/.1nsort.bam}
    tmpbam2=../tmp/${sam/.sam/.2fix.bam}
    tmpbam3=../tmp/${sam/.sam/.3csort.bam}
    bammarkdup=../markdup/${sam/.sam/.markdup.bam}
    bamrmdup=../rmdup/${sam/.sam/.rmdup.bam}
    cleanbam=../../BAM/${sam/.sam/.bam}
    stats=../markdup/stats/${sam/.sam/_dup.stats}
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
    echo markdup # will be used for bamQC
    samtools markdup -@ 24 $tmpbam3 $bammarkdup ## needs to be coordinate sorted and have fixmate annotations
    echo index markdup
    samtools index -@ 24 $bammarkdup ## bamQC on markdup needs the index

    echo stats
    samtools stats -@ 24 $bammarkdup > $stats ## stats with the dups marked but not removed
    echo rmdup
    samtools markdup -@ 24 -r $tmpbam3 $bamrmdup ## remove the dup with -r
    echo removing blacklist
    bedtools intersect -a $bamrmdup -b $blacklist -v > $cleanbam ## take the inverse (-v) of the intersection with the blacklist
    echo index cleanbam
    samtools index -@ 24 $cleanbam

    echo deleting tmp files
    rm $tmpsam $tmpbam1 $tmpbam2 $tmpbam3
done;

echo JOB DONE sort bam $(date)