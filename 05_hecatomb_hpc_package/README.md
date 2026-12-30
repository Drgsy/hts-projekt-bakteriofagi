# Hecatomb 1.0.1 co-assembly of PRJNA434744: package for a larger machine / HPC

Why: in the 4-CPU / 15 GB cloud container, Hecatomb 1.0.1's fastp step (adapter list
`contaminants/vector_contaminants.fa`, 3138 sequences, `--dedup --dup_calc_accuracy 4`)
ran at roughly 1,600 reads per minute, measured on SRR6872422 while another job shared the CPUs.
That is an estimate of several days for all 16,849,221 read pairs, longer than the container stays up.

## Steps
1. `conda env create -f environment.yml && conda activate hecatomb101`
   (python 3.10 + snakemake 7.8.5; the newest snakemake 9 / python 3.15 that conda picks by default
   is too new for this 2022 workflow. Put `channels: [conda-forge, bioconda]` in ~/.condarc.)
2. `bash 01_download.sh` writes `reads/<SRR>_R1/_R2.fastq.gz` and `samples.tsv`.
   Expected pair counts are in `../01_tabele/run_manifest.tsv` (all 18 matched ENA in our download).
3. Set CPU/RAM fields in `hecatomb.config.yaml` to your node (defaults: BigJob 24 CPU / 64 GB,
   MediumJob 16 / 32 GB, SmallJob 8 / 16 GB). These change runtime only, not results.
4. `bash 02_run_hecatomb.sh`
5. `bash 03_run_hecatomb_pilot.sh` (pilot SRR6872432 alone, for the Hecatomb vs metaSPAdes comparison).
6. Keep the output files listed at the end of `02_run_hecatomb.sh`, for both runs.

## Notes
- Hecatomb 1.0.1 has no `--preprocess paired` option (that flag is from newer Hecatomb); paired mode is
  the default when `--reads` is a 3-column TSV.
- Host filtering: `--host human` (Hecatomb default, virus-masked human reference). Documented as chosen mode.
- The Flye graph is `PROCESSING/ASSEMBLY/CONTIG_DICTIONARY/FLYE/assembly_graph.gfa`; newer Hecatomb
  calls the equivalent file `cross_assembly.gfa`. The authors' own Wastewater graph on Zenodo
  (10.5281/zenodo.8137197, Wastewater.zip) is also named `assembly_graph.gfa`.
- Minimap2 index of the human host needs about 10 GB RAM; building it failed once at 15 GB when other jobs ran.
