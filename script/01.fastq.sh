### We run fastqc, then trim with fastp, then run again fastqc
source config.sh
cd $work_dir/raw
output_dir="../fastq"
mkdir fastqc $output_dir/fastp $output_dir/fastqc

fastqc -t $cores run1*.fastq.gz -o fastqc
cd fastqc
multiqc .
cd ..

listR2=($(ls *R2*run1*fastq.gz)) # get all R2 to make sure we get only the paired-end
len=${#listR2[*]}

## PE
for i in $(seq 0 1 $(($len-1)));
do
	f2=${listR2[$i]}
	clean_f2=${f2/.fastq.gz/.clean.fastq.gz}
	f1=${f2/R2/R1} # get the R1 from the R2
	clean_f1=${f1/.fastq.gz/.clean.fastq.gz}
	echo "$(($i+1)) / $len"
	echo "Processing $f1 and $f2 into $clean_f1 and $clean_f2"

	fastp -i $f1 -I $f2 -o $output_dir/$clean_f1 -O $output_dir/$clean_f2 \
	--adapter_sequence $adapter_sequence \
	--html $output_dir/fastp/${clean_f1/_R1.clean.fastq.gz/.html} \
	-j $output_dir/fastp/${clean_f1/_R1.clean.fastq.gz/.json} \
	--thread $cores # -l 57 --max_len1 59
	
	echo "Finished fastp for $f1 and $f2"
done;

## SE
# listchip=($(ls *fastq.gz))
# len=${#listchip[*]}

# for i in $(seq 0 1 $(($len-1)));
# do
# 	f=${listchip[$i]}
# 	clean_f=${f/.fastq.gz/.clean.fastq.gz}
# 	echo "$(($i+1)) / $len"
# 	echo "Processing $f into $clean_f"

# 	fastp -i $f -o $output_dir/$clean_f \
# 	--adapter_sequence $adapter_sequence \
# 	--html $output_dir/fastp/${clean_f/.clean.fastq.gz/.html} \
# 	-j $output_dir/fastp/${clean_f/.clean.fastq.gz/.json} \
# 	--thread 16 # -l 57 --max_len1 59
	
# 	echo "Finished fastp for $f"
# done;

cd $output_dir
fastqc -t $cores *run1*.fastq.gz -o fastqc
cd fastqc
multiqc .
cd ../fastp
multiqc .

echo "JOB DONE fastq"