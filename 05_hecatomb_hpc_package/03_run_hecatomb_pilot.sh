#!/bin/bash
# Hecatomb 1.0.1 on the pilot sample only (SRR6872432, WW_undil_A), same raw FASTQ as the metaSPAdes 100% run.
set -euo pipefail
mkdir -p pilot && cd pilot
printf "SRR6872432\t%s\t%s\n" "$PWD/../reads/SRR6872432_R1.fastq.gz" "$PWD/../reads/SRR6872432_R2.fastq.gz" > samples_pilot.tsv
hecatomb run --reads samples_pilot.tsv --configfile ../hecatomb.config.yaml --threads 16 \
  --results hecatomb_out --host human \
  --snake=-p --snake=hecatomb_out/RESULTS/assembly.fasta 2>&1 | tee hecatomb_run.log
