cd ./BAM

fastqc -t 12 *.bam -o fastqc
cd fastqc
multiqc .
cd ..