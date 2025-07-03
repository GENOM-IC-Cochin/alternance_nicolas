source config.sh
cd $work_dir/BAM

fastqc -t 12 *.bam -o fastqc
cd fastqc
multiqc .
cd ..