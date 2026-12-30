P=SRR6872432
cd /work/pilot/subsets
for f in 1.00 0.50 0.25; do
  pct=$(python3 -c "print(int(float('$f')*100))")
  seqkit sample -p $f -s 42 -j 2 /work/raw/${P}_R1.fastq.gz -o ${P}_${pct}pct_R1.fastq.gz 2>> subsample.log
  seqkit sample -p $f -s 42 -j 2 /work/raw/${P}_R2.fastq.gz -o ${P}_${pct}pct_R2.fastq.gz 2>> subsample.log
done
cd /work/pilot/fastp
fastp -i /work/raw/${P}_R1.fastq.gz -I /work/raw/${P}_R2.fastq.gz -o pilot_clean_R1.fastq.gz -O pilot_clean_R2.fastq.gz --detect_adapter_for_pe --qualified_quality_phred 20 --length_required 50 --thread 4 -h fastp.html -j fastp.json > fastp.log 2>&1
echo PREPDONE
