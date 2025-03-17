work_dir=/path/to/working/directory
cd $work_dir

mkdir raw fastq MAP BAM BED BOWTIE
mkdir MAP/SAM MAP/markdup MAP/markdup/stats MAP/tmp MAP/rmdup \
	 BAM/samtools BAM/deeptools BAM/diffbind\
	 BED/raw BED/macs3 BED/epic2 BED/merged \
	 fastq/fastqc fastq/fastp raw/fastqc 

for hg in ~/BOWTIE/hg38/hg38* # directory where the reference genome is
do
    ln -s $hg BOWTIE/$(basename $hg)
done
ln -s ~/BOWTIE/hg38-blacklist.v2.bed BOWTIE/hg38-blacklist.v2.bed



cp ../NGS20-001-chip-3/raw/*.fastq.gz ./raw
# cp ../NGS20-001-chip-3/raw/removed ./raw -r

echo JOB DONE setup