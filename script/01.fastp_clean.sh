echo START fastq cleaning
work_dir=/datas/PROJETS/2020/NGS20-001-chip3
cd $work_dir
cd raw
output_dir="$work_dir/fastq"

echo fastqc
fastqc -t 16 *run1*.fastq.gz -o fastqc


listR2=($(ls *run1*R2*fastq.gz))
len=${#listR2[*]}

for i in $(seq 0 1 $(($len-1)));
do
	f2=${listR2[$i]}
	clean_f2=${f2/.fastq.gz/.clean.fastq.gz}
	f1=${f2/R2/R1}
	clean_f1=${f1/.fastq.gz/.clean.fastq.gz}
	echo "$(($i+1)) / $len"
	echo "Processing $f1 and $f2 into $clean_f1 and $clean_f2"

	fastp -i $f1 -I $f2 -o $output_dir/$clean_f1 -O $output_dir/$clean_f2 \
	--html $output_dir/fastp/${clean_f1/_R1.clean.fastq.gz/.html} \
	-j $output_dir/fastp/${clean_f1/_R1.clean.fastq.gz/.json} \
	--thread 16 -l 57 
	
	echo "Finished fastp for $f1 and $f2"
done;

listchip=($(ls *chip*run1*fastq.gz))
len=${#listchip[*]}

for i in $(seq 0 1 $(($len-1)));
do
	f=${listchip[$i]}
	clean_f=${f/.fastq.gz/.clean.fastq.gz}
	echo "$(($i+1)) / $len"
	echo "Processing $f into $clean_f"

	fastp -i $f -o $output_dir/$clean_f \
	--adapter_sequence AGATCGGAAGAGCACACGTCTGAACTCCAGTCA \
	--html $output_dir/fastp/${clean_f/.clean.fastq.gz/.html} \
	-j $output_dir/fastp/${clean_f/.clean.fastq.gz/.json} \
	--thread 16 -l 57 --max_len1 59
	
	echo "Finished fastp for $f"
done;

cd $output_dir
echo fastqc clean
fastqc -t 16 *run1*.fastq.gz -o fastqc

echo "JOB DONE 01"