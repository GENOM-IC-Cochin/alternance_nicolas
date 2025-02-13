## activate environment first

echo START sicer
work_dir=/datas/PROJETS/2020/NGS20-001-chip3
cd $work_dir/BAM
output_dir=$work_dir/BED/sicer

## chip with input SE
for input in Input*.bam
do
    echo $input
    repl=${input/Input_/}
    for bam in H*$repl
    do
        echo $bam
        echo "processing on $bam : $(date)"

        if [[ $(echo $bam | grep -icE "H3K9me3|H4K20me3|H3K27me3") -eq 1 ]]; then
            echo broad
            sicer --treatment_file $bam --control_file $input  --output_directory $output_dir/ \
            --species hg38 --false_discovery_rate 0.01 --gap_size 600 --window_size 200 --cpu 22 --verbose
        elif [[ $(echo $bam | grep -icE "H3K4me3|CTCF|ORC") -eq 1 ]]; then 
            echo narrow
            sicer --treatment_file $bam --control_file $input --output_directory $output_dir/ \
            --species hg38 --false_discovery_rate 0.05 --gap_size 600 --window_size 200 --cpu 22
        fi
        echo "done" : $(date)
    done
done

## handmade and active motif PE
for bam in $(ls *.bam | grep -E "_H_|_AM_")
do
    echo $bam
    echo "processing on $bam : $(date)"

    if [[ $(echo $bam | grep -icE "H3K9me3|H4K20me3|H3K27me3") -eq 1 ]]; then
        echo broad
        sicer --treatment_file $bam  --output_directory $output_dir/ \
        --species hg38 --false_discovery_rate 0.01 --gap_size 600 --window_size 200 --cpu 22
    elif [[ $(echo $bam | grep -icE "H3K4me3|CTCF|ORC") -eq 1 ]]; then 
        echo narrow
        sicer --treatment_file $bam  --output_directory $output_dir/ \
        --species hg38 --false_discovery_rate 0.05 --gap_size 600 --window_size 200 --cpu 22
    fi
    echo "done" : $(date)
done

echo JOB DONE sicer