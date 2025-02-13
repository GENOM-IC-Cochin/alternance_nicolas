cd /datas/PROJETS/2020/NGS20-001-chip3
echo START setup

mkdir raw fastq MAP BAM BED BOWTIE
mkdir MAP/SAM MAP/markdup MAP/stats MAP/tmp MAP/rmdup \
	 BAM/samtools BAM/deeptools BAM/diffbind\
	 BED/raw BED/macs3 BED/epic2 BED/merged \
	 fastq/fastqc fastq/fastp raw/fastqc 


for hg in ~/BOWTIE/hg38noYM/hg38*
do
    ln -s $hg ${hg/"/home/aubourg/BOWTIE/hg38noYM"/"BOWTIE/"}
done
ln -s ~/BOWTIE/hg38-blacklist.v2.bed BOWTIE/hg38-blacklist.v2.bed



cp ../NGS20-001-chip-3/raw/*.fastq.gz ./raw
# cp ../NGS20-001-chip-3/raw/removed ./raw -r

echo JOB DONE setup