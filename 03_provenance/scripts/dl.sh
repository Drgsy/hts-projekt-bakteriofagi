#!/bin/bash
# Download PRJNA434744 runs.
# prefetch cannot resolve accessions from this sandbox (NCBI locate service blocked), so the
# identical .sra object is fetched from the NCBI SRA AWS Open Data mirror (sra-pub-run-odp),
# then converted with fasterq-dump --split-files, gzipped and renamed to <SRR>_R1/_R2.fastq.gz
cd /work/raw
mkdir -p sra tmp
for s in $(cat runs.txt); do
  [ -s ${s}_R2.fastq.gz ] && continue
  curl -sSf -o sra/$s.sra "https://sra-pub-run-odp.s3.amazonaws.com/sra/$s/$s" >> dl.log 2>&1 || { echo "FAIL curl $s" >> dl.log; continue; }
  vdb-validate sra/$s.sra >> dl.log 2>&1 || echo "WARN validate $s" >> dl.log
  fasterq-dump sra/$s.sra --split-files --threads 4 -O tmp >> dl.log 2>&1 || { echo "FAIL fqd $s" >> dl.log; continue; }
  pigz -p 4 tmp/${s}_1.fastq tmp/${s}_2.fastq
  mv tmp/${s}_1.fastq.gz ${s}_R1.fastq.gz
  mv tmp/${s}_2.fastq.gz ${s}_R2.fastq.gz
  echo "DONE $s" >> dl.log
done
echo ALLDONE >> dl.log
