# alignement_from_log log/02.mapping.log
# will output the extracted alignement rates in Stdout

paste <(grep -Po "(?<=Starting bowtie2 mapping on ).*(?=_R1.clean.fastq.gz)" $1) <(grep -Po "[0-9]*\.[0-9]*(?=% overall alignment rate)" $1)