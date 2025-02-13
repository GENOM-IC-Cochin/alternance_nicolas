cd /datas/PROJETS/2020/NGS20-001-chip3
cd raw
echo rename
## mark_cond_meth_Rep_spe_R

for rawf in *.fastq.gz
do
    f=$(basename $rawf .fastq.gz)
    if [[ $f =~ ^[0-9] ]]; then
        # 13_EF10_9733_H3K4me3_S17_L001_R1_001.fastq.gz  
        echo handmade
        mark=$(echo $f | cut -d '_' -f 4)
        cond=$(echo $f | cut -d '_' -f 2)
        meth=H
        spe=$(echo $f | cut -d '_' -f 3,5)
        spe=${spe/_/-}
        R=$(echo $f | cut -d '_' -f 7)
        rep=Rep1
        newf="$mark"_"$cond"_"$meth"_"$rep"_"$spe"_$R.fastq.gz
        echo $rawf $newf
        # mv $rawf $newf

    elif [[ $f =~ ^(EF10|AJ) ]]; then
        # AJ_39060_H3K4me3_S1_L001_R1_001.fastq.gz
        echo AM
        mark=$(echo $f | cut -d '_' -f 3)
        cond=$(echo $f | cut -d '_' -f 1)
        meth=AM
        spe=$(echo $f | cut -d '_' -f 2,4)
        spe=${spe/_/-}
        R=$(echo $f | cut -d '_' -f 6)
        rep=Rep1
        newf="$mark"_"$cond"_"$meth"_"$rep"_"$spe"_$R.fastq.gz
        echo $rawf $newf
        # mv $rawf $newf

    elif [[ $f =~ ^H ]]; then 
        # H3K4me3_AJ_Rep1_R1_cleaned.fastq.gz
        echo chip 
        mark=$(echo $f | cut -d '_' -f 1)
        cond=$(echo $f | cut -d '_' -f 2)
        meth=chip
        spe=""
        R=$(echo $f | cut -d '_' -f 4)
        rep=$(echo $f | cut -d '_' -f 3)
        newf="$mark"_"$cond"_"$meth"_"$rep"_"$spe"_$R.fastq.gz
        echo $rawf $newf
        # mv $rawf $newf

    elif [[ $f =~ ^Input ]]; then
        # Input_AJ_Rep1_R1_cleaned.fastq.gz
        echo input 
        mark=$(echo $f | cut -d '_' -f 1)
        cond=$(echo $f | cut -d '_' -f 2)
        meth=chip
        spe=""
        R=$(echo $f | cut -d '_' -f 4)
        rep=$(echo $f | cut -d '_' -f 3)
        newf="$mark"_"$cond"_"$meth"_"$rep"_"$spe"_$R.fastq.gz
        echo $rawf $newf
        # mv $rawf $newf
        
    fi 
done