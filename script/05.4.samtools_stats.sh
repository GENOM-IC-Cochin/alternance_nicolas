source config.sh
cd $work_dir/BAM

listbam=($(ls *.bam))
len=${#listbam[*]}

for i in $(seq 0 1 $(($len-1)));
do
	bam=${listbam[$i]}
    stats=samtools/${bam/.bam/.stats}
    echo $(($i+1)) / $len : stats on $bam
    samtools stats -@ 24 $bam > $stats
    mkdir ${bam/.bam/-plots}
    plot-bamstats -p samtools/${bam/.bam/-plots}/${bam/.bam/-plots} $stats
done;

echo JOB DONE samtools QC