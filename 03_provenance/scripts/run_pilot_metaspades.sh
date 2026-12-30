#!/bin/bash
# metaSPAdes 3.15.5 on pilot SRR6872432 (WW_undil_A): 25%, 50%, 100% paired subsets (seqkit -s 42), identical parameters.
# Spec asked for -t 16 -m 64; this container has 4 CPUs / 15 GB RAM, so -t 4 -m 14 is used for every run.
P=SRR6872432
S=/work/pilot/subsets
for pct in 25 50 100; do
  O=/work/results/$P/metaspades_3.15.5/${pct}pct
  mkdir -p $O
  [ -s $O/metaspades_out/contigs.fasta ] && continue
  CMD="spades.py --meta -1 $S/${P}_${pct}pct_R1.fastq.gz -2 $S/${P}_${pct}pct_R2.fastq.gz -o $O/metaspades_out -t 4 -m 14"
  echo "$CMD" > $O/command.sh
  $CMD > $O/run.log 2>&1
done
# Preprocessing sensitivity check (not part of the main replicate): fastp-cleaned pilot reads
O=/work/results/$P/metaspades_3.15.5_fastp_control/100pct
mkdir -p $O
if [ ! -s $O/metaspades_out/contigs.fasta ]; then
  CMD="spades.py --meta -1 /work/pilot/fastp/pilot_clean_R1.fastq.gz -2 /work/pilot/fastp/pilot_clean_R2.fastq.gz -o $O/metaspades_out -t 4 -m 14"
  echo "$CMD" > $O/command.sh
  $CMD > $O/run.log 2>&1
fi
echo PILOT_SPADES_DONE
