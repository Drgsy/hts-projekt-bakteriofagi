#!/bin/bash
# Hecatomb 1.0.1 co-assembly of all 18 samples (single pooled assembly graph, as in Phables paper)
# Edit hecatomb.config.yaml BigJob/MediumJob/SmallJob CPU and Mem to match your node before running.
set -euo pipefail
hecatomb install                      # one-off database download (~large; S3 mirror)
hecatomb run --reads samples.tsv --configfile hecatomb.config.yaml --threads 16 \
  --results hecatomb_out --host human \
  --snake=-p --snake=hecatomb_out/RESULTS/assembly.fasta 2>&1 | tee hecatomb_run.log
# Outputs to hand back:
#   hecatomb_out/RESULTS/assembly.fasta
#   hecatomb_out/PROCESSING/ASSEMBLY/CONTIG_DICTIONARY/FLYE/assembly_graph.gfa   (= cross_assembly.gfa in newer Hecatomb)
#   hecatomb_out/PROCESSING/ASSEMBLY/CONTIG_DICTIONARY/FLYE/assembly_info.txt, hecatomb_out/STDERR, hecatomb_out/BENCHMARKS, hecatomb_out/hecatomb.*.yaml, hecatomb_run.log
