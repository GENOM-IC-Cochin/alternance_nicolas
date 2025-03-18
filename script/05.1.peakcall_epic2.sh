source ./config.sh
cd $work_dir/BAM
output_dir=../BED/epic2

## with input
# for input in Input*.bam
# do
#     echo $input
#     repl=${input/Input_/}
#     for bam in *$repl # for each mark that fit the input
#     do
#         echo "processing on $bam : $(date)"

#         if [[ $(echo $bam | grep -icE "H3K9me3|H4K20me3|H3K27me3") -eq 1 ]]; then
#             echo broad
#             epic2 --treatment $bam --control $input --guess-bampe --output $output_dir/${bam/.bam/.bed} \
#             -gn hg38 --false-discovery-rate 0.01
#         elif [[ $(echo $bam | grep -icE "H3K4me3|CTCF|ORC") -eq 1 ]]; then
#             echo narrow
#             epic2 --treatment $bam --control $input --guess-bampe --output $output_dir/${bam/.bam/.bed} \
#             -gn hg38 --false-discovery-rate 0.05
#         fi
#         echo "done" : $(date)
#     done
# done

## no input
for bam in $(ls *run1*.bam | grep -E "_H_|_AM_")
do
    echo $bam
    echo "processing on $bam : $(date)"

    if [[ $(echo $bam | grep -icE "H3K9me3|H4K20me3|H3K27me3") -eq 1 ]]; then
        echo broad
        epic2 --treatment $bam --guess-bampe --output $output_dir/${bam/.bam/.bed} \
        -gn hg38 --false-discovery-rate 0.01
    elif [[ $(echo $bam | grep -icE "H3K4me3|CTCF|ORC") -eq 1 ]]; then 
        echo narrow
        epic2 --treatment $bam --guess-bampe --output $output_dir/${bam/.bam/.bed} \
        -gn hg38 --false-discovery-rate 0.05
    fi
    echo "done" : $(date)
done

echo JOB DONE epic2