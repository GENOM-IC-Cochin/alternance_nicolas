work_dir=/datas/PROJETS/2020/NGS20-001-chip3
cd $work_dir/MAP/SAM
echo compressing SAM files $(date)
xz -T24 -v -9 *.sam
echo JOB DONE compression