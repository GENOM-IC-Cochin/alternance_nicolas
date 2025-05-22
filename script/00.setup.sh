source config.sh
cd $work_dir

mkdir raw fastq MAP BAM BED BOWTIE
mkdir MAP/SAM MAP/markdup MAP/markdup/stats MAP/tmp MAP/rmdup \
	 BAM/samtools BAM/deeptools BAM/diffbind\
	 BED/raw BED/macs3 BED/epic2 BED/merged \
	 fastq/fastqc fastq/fastp raw/fastqc 

for hg in ~/BOWTIE/hg38/hg38* # directory where the reference genome is
do
    ln -s $hg BOWTIE/$(basename $hg) # make a symbolic link for each bowtie ref file
done
ln -s ~/BOWTIE/hg38-blacklist.v2.bed BOWTIE/hg38-blacklist.v2.bed # symbolic link of the blacklist

for file in $raw_dir/*; # $raw_dir in config.sh
do
    ln -s "$file" raw/$(basename "$file"); # link raw files
done

echo JOB DONE setup