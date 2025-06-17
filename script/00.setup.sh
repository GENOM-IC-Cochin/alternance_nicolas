source config.sh
reference_genome=/datas/REFERENCES/hg38/hg38*
cd $work_dir

mkdir raw fastq MAP BAM BED GENOME

for hg in $reference_genome # in config.sh
do
    ln -s $hg GENOME/$(basename $hg) # make a symbolic link for each bt2 ref file
done
ln -s /datas/REFERENCES/hg38/hg38-blacklist.v2.bed GENOME/hg38-blacklist.v2.bed # symbolic link of the blacklist

echo JOB DONE setup