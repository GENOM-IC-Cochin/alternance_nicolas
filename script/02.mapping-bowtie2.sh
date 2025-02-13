echo START mapping-bowtie2.sh $(date)
work_dir=/datas/PROJETS/2020/NGS20-001-chip3
cd $work_dir/fastq
output_dir=$work_dir/MAP/SAM
bowtie_dir=$work_dir/BOWTIE

## PE
listR2=($(ls *run1*R2*fastq.gz))
len=${#listR2[*]}

for i in $(seq 0 1 $(($len-1)));
do
	f2=${listR2[$i]}
	f1=${f2/R2/R1}
	echo $(($i+1)) / $len : Starting bowtie2 mapping on $f1 and $f2
	bowtie2 --threads 24 --trim3 1 -N 1 --very-sensitive \
	--no-unal -x $bowtie_dir/hg38noYM -1 $f1 -2 $f2 \
	-S $output_dir/${f1/_R1.clean.fastq.gz/.sam} --seed 4

	echo "Mapping finished successfully for $f1 and $f2" $(date)
done;

## SE
listchip=($(ls *chip*run1*fastq.gz))
len=${#listchip[*]}

for i in $(seq 0 1 $(($len-1)));
do
	fastq=${listchip[$i]}
	echo $(($i+1)) / $len : Starting bowtie2 mapping on $fastq
    bowtie2 --threads 24 --trim3 1 -N 1 --very-sensitive \
	--no-unal -x $bowtie_dir/hg38noYM -U $fastq \
	-S $output_dir/${fastq/_R1.clean.fastq.gz/.sam} --seed 4
	
	echo "Mapping finished successfully for $fastq" $(date)
done;

listchip=($(ls Input*run1*fastq.gz))
len=${#listchip[*]}

for i in $(seq 0 1 $(($len-1)));
do
	fastq=${listchip[$i]}
	echo $(($i+1)) / $len : Starting bowtie2 mapping on $fastq
    bowtie2 --threads 24 --trim3 1 -N 1 --very-sensitive \
	--no-unal -x $bowtie_dir/hg38noYM -U $fastq \
	-S $output_dir/${fastq/_R1.clean.fastq.gz/.sam} --seed 4
	
	echo "Mapping finished successfully for $fastq" $(date)
done;

echo JOB DONE $(date) mapping