work_dir=/datas/PROJETS/2020/NGS20-001-chip3
cd $work_dir/MAP/rmdup
echo START bam cleaning
output_dir=$work_dir/BAM

listbam=($(ls *run1*.rmdup.bam))
len=${#listbam[*]}

for i in $(seq 0 1 $(($len-1)));
do
	bam=${listbam[$i]}
	cleanbam=${bam/.rmdup.bam/.bam}

	echo "$(($i+1)) / $len : $bam to $cleanbam processing : $(date)"

	## We already removed the chr Y and M with the mapping (modified genome file)
	## and the (alt fix novel random) with the 03.sam_sort_rmdup, when it was a sam 

	echo removing blacklist
	bedtools intersect -a $bam -b $work_dir/BOWTIE/hg38-blacklist.v2.bed -v > $output_dir/$cleanbam
	
	echo indexing $cleanbam
	samtools index -@ 24 $output_dir/$cleanbam

	echo removing inter
	rm $inter
done;

echo JOB DONE bam clean