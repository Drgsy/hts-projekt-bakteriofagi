cd /work/qc
fastqc --threads 4 --outdir /work/qc/fastqc /work/raw/*.fastq.gz > /work/qc/fastqc.log 2>&1
multiqc -f -o /work/qc/multiqc /work/qc/fastqc > /work/qc/multiqc.log 2>&1
echo QCDONE >> /work/qc/fastqc.log
