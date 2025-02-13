echo START cross bed
work_dir=/datas/PROJETS/2020/NGS20-001-chip3
cd $work_dir/BED
listbed=($(ls *.bed))
echo ${listbed[*]}

bedtools multiinter -header -g $work_dir/BOWTIE/h38noYM.fa.fai \
 -empty -i ${listbed[*]} > multiinterbed.dat

echo JOB DONE cross bed