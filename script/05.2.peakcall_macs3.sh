## activate environment first

echo START macs3
work_dir=/datas/PROJETS/2020/NGS20-001-chip3
cd $work_dir/BAM
output_dir=$work_dir/BED/macs3

## chip with input SE
for input in Input*run1*.bam
do
    echo $input
    repl=${input/Input_/}
    for bam in H*$repl
    do
        echo $bam
        echo "processing on $bam : $(date)"

        if [[ $(echo $bam | grep -icE "H3K9me3|H4K20me3|H3K27me3") -eq 1 ]]; then
            echo broad
            macs3 callpeak -t $bam -c $input -f BAM --outdir $output_dir \
            -n ${bam/.bam/} -g hs --qvalue 0.01 --broad --broad-cutoff 0.1
        elif [[ $(echo $bam | grep -icE "H3K4me3|CTCF|ORC") -eq 1 ]]; then
            echo narrow
            macs3 callpeak -t $bam -c $input -f BAM --outdir $output_dir \
            -n ${bam/.bam/} -g hs --qvalue 0.05
        fi
        echo "done" : $(date)
    done
done

## handmade and active motif PE
for bam in $(ls *run1*.bam | grep -E "_H_|_AM_")
do
    echo $bam
    echo "processing on $bam : $(date)"

    if [[ $(echo $bam | grep -icE "H3K9me3|H4K20me3|H3K27me3") -eq 1 ]]; then
        echo broad
        macs3 callpeak -t $bam -f BAMPE --outdir $output_dir \
        -n ${bam/.bam/} -g hs --qvalue 1e-5 --nolambda --broad --broad-cutoff 0.1
    elif [[ $(echo $bam | grep -icE "H3K4me3|CTCF|ORC") -eq 1 ]]; then 
        echo narrow
        macs3 callpeak -t $bam -f BAMPE --outdir $output_dir \
        -n ${bam/.bam/} -g hs --qvalue 1e-5 --nolambda
    fi
    echo "done" : $(date)
done

echo JOB DONE macs3