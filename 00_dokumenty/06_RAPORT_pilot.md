# HTS pilot: SRR6872432 (PRJNA434744) — workstation / WSL Ubuntu 26.04.1

Report of the pilot run on a workstation (WSL2, Ubuntu 26.04.1).
The large outputs (assembly.fasta, the GFA files, FASTQ) are not included in this repository; this folder holds the text records.

Machine: 16 CPU, 61 GB RAM + 16 GB swap (WSL). Jobs run with 8 threads, 48 GB cap.
Scripts: 01_setup.sh, 02_download.sh, 03_hecatomb_install.sh, 04_hecatomb_run.sh, 05_spades.sh (raw + fastp control), 07_quast.sh. Logs and `/usr/bin/time -v` files were kept in the pilot working directory (not included); the exact commands are in `03_provenance/commands_pilot.sh`.

## Time and peak RAM per step

| step | wall time | peak RSS |
|---|---|---|
| env hecatomb / env spades | 0:32 / 0:37 | 0.8 / 0.3 GB |
| curl SRA (350 MB) + fasterq-dump + pigz | ~5 min + 2 s + 17 s | - |
| hecatomb install (databases, 59 GB) | 3:18:23 | 0.05 GB |
| hecatomb run | 2:58:02 | 43.9 GB |
| metaSPAdes raw (metaspades_100pct) | 1:03:35 | 33.4 GB |
| fastp (control) | 0:21 | 1.4 GB |
| metaSPAdes on fastp reads (metaspades_fastp_control) | 54:02 | 26.0 GB |
| QUAST | 0:04 | 0.3 GB |

Hecatomb per rule (`hecatomb_out/BENCHMARKS`, s / max_rss MB): fastp_preprocessing 9116 / 9750; megahit 672 / 497;
population_assembly (Flye) 469 / 14900; kmer_normalization 108 / 39828; rescue_read_kmer_normalization 37 / 35851;
host_removal_mapping 72 / 6379; create_host_index 39 / 7227.

Note: Hecatomb's fastp (0.23.2) trims against `vector_contaminants.fa` (3138 sequences) with `--dedup`, which took
2.5 h of the 2 h 58 min. The standalone fastp 1.4.0 on the same reads took 21 s. This is why the full 18-sample
co-assembly was estimated at 2-3 days on this machine (the actual run took 25 h 15 min with 12 threads, see `01_RAPORT_zlozenia.md`), and why it could not run in the 4-CPU / 15 GB cloud container.

## Reads

Raw: 984,248 pairs (R1 275.2 Mbp, R2 276.1 Mbp), matching the ENA record. After fastp: 915,693 pairs.

## Outputs (pilot working directory, not included)

- `hecatomb_out/RESULTS/assembly.fasta`
- `hecatomb_out/PROCESSING/ASSEMBLY/CONTIG_DICTIONARY/FLYE/assembly_graph.gfa` (8,345,112 B)
- `metaspades_100pct/contigs.fasta`, `metaspades_100pct/assembly_graph_after_simplification.gfa` (50,875,840 B)
- `metaspades_fastp_control/contigs.fasta`, `metaspades_fastp_control/assembly_graph_after_simplification.gfa` (49,454,246 B)
- `quast_out/report.tsv`, `quast_out/report.html`

## QUAST (--min-contig 500)

See `01_tabele/quast_pilot.tsv`.

| metric | hecatomb | metaspades_100pct | metaspades_fastp_control |
|---|---|---|---|
| # contigs (>= 500 bp) | 4070 | 24511 | 24037 |
| Total length | 8,264,834 | 24,160,288 | 23,644,312 |
| Largest contig | 15,411 | 17,495 | 18,375 |
| N50 | 2194 | 999 | 1001 |
| GC (%) | 45.88 | 43.44 | 43.32 |

## seqkit stats -a -T (all contigs, no length cutoff)

| file | num_seqs | sum_len | min | avg | max | N50 | GC% |
|---|---|---|---|---|---|---|---|
| hecatomb assembly.fasta | 4070 | 8,264,834 | 1004 | 2030.7 | 15,411 | 2194 | 45.88 |
| metaspades_100pct contigs.fasta | 84,846 | 39,300,128 | 55 | 463.2 | 17,495 | 598 | 42.63 |
| metaspades_fastp_control contigs.fasta | 81,174 | 38,473,705 | 55 | 474.0 | 18,375 | 598 | 42.52 |

seqkit counts every contig; QUAST counts only contigs of at least 500 bp, hence the different N50 and GC for metaSPAdes.
Hecatomb's own `CONTIG_MINLENGTH: 1000` is why its shortest contig is 1004 bp.

## Versions

micromamba 2.10.0. hecatomb env: hecatomb 1.0.1, snakemake-minimal 7.8.5, mamba 1.5.12, python 3.10.22.
spades env: SPAdes 3.15.5, QUAST 5.3.0, seqkit 2.14.0, fastp 1.4.0, sra-tools 3.4.1, minimap2 2.31, python 3.10.22.
Conda envs snakemake built for the Hecatomb rules: fastp 0.23.2, MEGAHIT 1.2.9, Flye 2.7.1-b1590 (with bbmap 38.90,
samtools 1.21), minimap2 2.31 (samtools 1.25), bbmap 38.90 (samtools 1.25), samtools 1.25.

Run timestamps: hecatomb 2026-12-27 23:13:50 to 2026-12-28 02:11:53; QUAST 02:12:03 to 02:12:07. All steps exited 0.
