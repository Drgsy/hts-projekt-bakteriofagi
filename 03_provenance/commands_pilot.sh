#!/bin/bash
# Exact commands run for the pilot on a workstation (WSL Ubuntu 26.04.1), 2026-12-27/28.
# Transcribed from the pilot's working-directory scripts. Every step ran under
# MAMBA_ROOT_PREFIX=$HOME/micromamba and was wrapped in /usr/bin/time -v; all exited 0.

## 01_setup.sh
micromamba create -y -n hecatomb -c conda-forge -c bioconda --channel-priority strict \
  hecatomb=1.0.1 python=3.10 snakemake-minimal=7.8.5 "mamba<2"
micromamba create -y -n spades -c conda-forge -c bioconda --channel-priority strict \
  spades=3.15.5 python=3.10 quast seqkit fastp pigz sra-tools

## 02_download.sh (in reads/)
curl -fsSL -o SRR6872432.sra https://sra-pub-run-odp.s3.amazonaws.com/sra/SRR6872432/SRR6872432
fasterq-dump --split-files --threads 8 ./SRR6872432.sra
pigz -p 8 SRR6872432_1.fastq SRR6872432_2.fastq   # then renamed to SRR6872432_R1/_R2.fastq.gz
seqkit stats -T -j 4 SRR6872432_R1.fastq.gz SRR6872432_R2.fastq.gz

## 03_hecatomb_install.sh  (databases, 59 GB, 3 h 18 min)
micromamba run -n hecatomb hecatomb install --threads 8

## 04_hecatomb_run.sh  (2 h 58 min, peak 43.9 GB)
micromamba run -n hecatomb hecatomb run --reads samples_pilot.tsv --configfile hecatomb.config.yaml \
  --threads 8 --results hecatomb_out --host human \
  --snake=-p --snake=hecatomb_out/RESULTS/assembly.fasta > logs/04_hecatomb_run.log 2>&1

## 05_spades.sh  (spades env)
spades.py --meta -1 reads/SRR6872432_R1.fastq.gz -2 reads/SRR6872432_R2.fastq.gz \
  -o metaspades_100pct -t 8 -m 48
fastp -i reads/SRR6872432_R1.fastq.gz -I reads/SRR6872432_R2.fastq.gz \
  -o reads_fastp/SRR6872432_R1.fastp.fastq.gz -O reads_fastp/SRR6872432_R2.fastp.fastq.gz \
  --detect_adapter_for_pe --qualified_quality_phred 20 --length_required 50 --thread 8 \
  -j reads_fastp/fastp.json -h reads_fastp/fastp.html
seqkit stats -T -j 4 reads_fastp/*.fastq.gz
spades.py --meta -1 reads_fastp/SRR6872432_R1.fastp.fastq.gz -2 reads_fastp/SRR6872432_R2.fastp.fastq.gz \
  -o metaspades_fastp_control -t 8 -m 48

## 07_quast.sh
quast.py --min-contig 500 --threads 4 -o quast_out \
  -l hecatomb,metaspades_100pct,metaspades_fastp_control \
  hecatomb_out/RESULTS/assembly.fasta metaspades_100pct/contigs.fasta metaspades_fastp_control/contigs.fasta
