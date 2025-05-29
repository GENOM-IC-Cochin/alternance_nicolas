### compress the raw sam files, maybe delete them once we are sure we don't need them
source config.sh
cd $work_dir/MAP/SAM
echo compressing SAM files $(date)
xz -T$cores -v -9 *.sam
echo JOB DONE compression