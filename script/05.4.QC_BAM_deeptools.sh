echo START deeptools fingerprint
work_dir=/datas/PROJETS/2020/NGS20-001-chip3
cd $work_dir/BAM

echo chipbroad
listchip=($(ls *chip*.bam | grep -E "H3K9me3|H4K20me3|H3K27me3"))
plotFingerprint -b ${listchip[*]} -plot deeptools/fingerprint_chipbroad.png -p 12 --smartLabels

echo chipbarrow
listchip=($(ls *chip*.bam | grep -E "H3K4me3|CTCF|ORC")) 
plotFingerprint -b ${listchip[*]} -plot deeptools/fingerprint_chipnarrow.png -p 12 --smartLabels

echo Inputchip
listchip=($(ls *chip*.bam | grep -E "Input"))
plotFingerprint -b ${listchip[*]} -plot deeptools/fingerprint_chipinput.png -p 12 --smartLabels

echo handmade
listH=($(ls *_H_*.bam))
plotFingerprint -b ${listH[*]} -plot deeptools/fingerprint_handmade.png -p 12 --smartLabels

echo active motif
listAM=($(ls *_AM_*.bam))
plotFingerprint -b ${listAM[*]} -plot deeptools/fingerprint_active-motif.png -p 12 --smartLabels

echo JOB DONE deeptools fingerprint