### we map, generate SAM with macs3 for paired-end and single-end
source config.sh
genome=$work_dir/GENOME/hg38
cd $work_dir/fastq
output_dir=../MAP/SAM
mkdir $output_dir

## PE
listR2=($(ls *R2*fastq.gz))
len=${#listR2[*]}

for i in $(seq 0 1 $(($len-1)));
do
	f2=${listR2[$i]}
	f1=${f2/R2/R1}
	echo $(($i+1)) / $len : Starting bowtie2 mapping on $f1 and $f2
	bowtie2 --threads 24 --trim3 1 -N 1 --very-sensitive --no-unal --seed 4 \
	-x $genome -1 $f1 -2 $f2 \
	-S $output_dir/${f1/_R1.clean.fastq.gz/.sam}

	echo "Mapping finished successfully for $f1 and $f2" $(date)
done;

## SE
listchip=($(ls *fastq.gz))
len=${#listchip[*]}

for i in $(seq 0 1 $(($len-1)));
do
	fastq=${listchip[$i]}
	echo $(($i+1)) / $len : Starting bowtie2 mapping on $fastq

    bowtie2 --threads 24 --trim3 1 -N 1 --very-sensitive --no-unal --seed 4 \
	 -x $genome -U $fastq \
	 -S $output_dir/${fastq/_R1.clean.fastq.gz/.sam} 
	
	echo "Mapping finished for $fastq" $(date)
done;

echo JOB DONE mapping $(date) 