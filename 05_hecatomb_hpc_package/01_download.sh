#!/bin/bash
# Download the 18 PRJNA434744 runs as <SRR>_R1/_R2.fastq.gz and write samples.tsv (3 columns, absolute paths)
set -euo pipefail
mkdir -p reads
for s in $(cat runs.txt); do
  [ -s reads/${s}_R2.fastq.gz ] && continue
  prefetch "$s" -O sra
  fasterq-dump "sra/$s/$s.sra" --split-files --threads 8 -O reads
  pigz -p 8 reads/${s}_1.fastq reads/${s}_2.fastq
  mv reads/${s}_1.fastq.gz reads/${s}_R1.fastq.gz
  mv reads/${s}_2.fastq.gz reads/${s}_R2.fastq.gz
done
for s in $(cat runs.txt); do printf "%s\t%s\t%s\n" "$s" "$PWD/reads/${s}_R1.fastq.gz" "$PWD/reads/${s}_R2.fastq.gz"; done > samples.tsv
