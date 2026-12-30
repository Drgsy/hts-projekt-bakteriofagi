# Przekazanie wyników etapu Assembly

Wszystkie duże pliki (FASTA, GFA, FASTQ) są na SzymonRTX, bo mają po kilkadziesiąt MB do kilku GB. Ścieżki podane są w formie bezwzględnej, w WSL.

## Dla zespołu Quality Check — FASTA + GFA

| plik | ścieżka | rozmiar |
|---|---|---|
| kontigi co-assembly (18 próbek) | `/home/szymon/hts_full/hecatomb_out/RESULTS/assembly.fasta` | 53 167 428 B |
| graf co-assembly (Flye) | `/home/szymon/hts_full/hecatomb_out/PROCESSING/ASSEMBLY/CONTIG_DICTIONARY/FLYE/assembly_graph.gfa` | 52 491 033 B |
| kontigi pilota (Hecatomb, SRR6872432) | `/home/szymon/hts_pilot/hecatomb_out/RESULTS/assembly.fasta` | — |
| graf pilota (Flye) | `/home/szymon/hts_pilot/hecatomb_out/PROCESSING/ASSEMBLY/CONTIG_DICTIONARY/FLYE/assembly_graph.gfa` | 8,3 MB |
| kontigi metaSPAdes 100 / 50 / 25% | `/home/szymon/hts_pilot/metaspades_{100,50,25}pct/contigs.fasta` | 39 / 26,9 / 16,4 MB |
| grafy metaSPAdes | te same katalogi, `assembly_graph_with_scaffolds.gfa` | — |

Obok grafu co-assembly leżą `assembly_info.txt`, `assembly_graph.gv`, `flye.log` i `contig_dictionary.stats`.

## Dla zespołu Data Analysis — GFA + pasujące FASTQ

- Graf: `/home/szymon/hts_full/hecatomb_out/PROCESSING/ASSEMBLY/CONTIG_DICTIONARY/FLYE/assembly_graph.gfa`
- Odczyty użyte do tego grafu: `/home/szymon/hts_full/reads/SRR68724{20..37}_R{1,2}.fastq.gz` — 36 plików, 6,6 GB, 16 849 221 par
- Odpowiednik dla pilota: graf z `/home/szymon/hts_pilot/hecatomb_out/...` i odczyty `/home/szymon/hts_pilot/reads/SRR6872432_R{1,2}.fastq.gz`

Decyzją Szymona przekazujemy **oba zestawy odczytów**:

**A. Surowe (tak robią autorzy Phables)**
`/home/szymon/hts_full/reads/SRR68724{20..37}_R{1,2}.fastq.gz` — 36 plików, 6,6 GB spakowane, 16 849 221 par.
Uwaga: `SRR6872432_R1/_R2` to dowiązania do `~/hts_pilot/reads/`. Jeśli potrzebne jest 36 niezależnych plików, trzeba je zastąpić kopiami.

**B. Po preprocessingu Hecatomb — ten etap odpowiada grafowi**
`/home/szymon/hts_full/hecatomb_out/PROCESSING/TMP/p04/` — 72 pliki (18 × 4), nieskompresowane, 16 GB:
`<SRR>_R1.all.fastq`, `<SRR>_R2.all.fastq` oraz `<SRR>_R{1,2}.singletons.fastq`.
To wyjście reguły `nonhost_read_combine`, czyli po fastp, po usunięciu odczytów ludzkich i po naprawie par, ale **przed normalizacją k-merów**. R1 i R2 mają równe liczby rekordów we wszystkich 18 próbkach, a sieroty są odłożone do plików `singletons` (232–1 309 na próbkę na stronę). Pokrycie liczone z tych plików ma sens.

**Czego NIE przekazywać:** `hecatomb_out/PROCESSING/ASSEMBLY/<SRR>_R{1,2}.norm.fastq` — to odczyty po normalizacji k-merów, które faktycznie trafiły do MEGAHIT. Liczebności są w nich spłaszczone, więc do analizy pokrycia się nie nadają.

Etapy pośrednie (po fastp, a przed usunięciem odczytów gospodarza) zostały przez snakemake posprzątane — `TMP` zawiera tylko `p04`, katalogów `p01`–`p03` już nie ma.

### Liczby odczytów na każdym etapie
Tabela per próbka: `/mnt/project-files/hts_assembly/coassembly_SzymonRTX/preprocessing_per_sample.tsv` (z plików `PROCESSING/STATS/p01/<SRR>.s1.stats.json`, fastp 0.23.2). Z 16 849 221 par fastp zostawił 15 519 456 (92,1%), a po usunięciu odczytów ludzkich zostało 14 460 030 (85,8% wyjściowych).

**Ważne dla Data Analysis:** udział odczytów ludzkich jest skrajnie nierówny. SRR6872433 stracił 74% par i zostało w nim tylko 148 529 par, SRR6872435 stracił 35,8%, a SRR6872420 32,3%, podczas gdy dwanaście próbek straciło poniżej 1%. Każda normalizacja pokrycia per próbka musi tę tabelę uwzględnić, inaczej te trzy próbki będą wyglądały na sztucznie puste.

## Provenance (w plikach projektu)

- `/mnt/project-files/hts_assembly/manifest/` — `run_manifest.tsv`, `samples.tsv`, `ena_filereport.tsv`
- `/mnt/project-files/hts_assembly/qc_raw/` — FastQC/MultiQC, `raw_qc.tsv`, `seqkit_raw_stats.tsv`
- `/mnt/project-files/hts_assembly/coassembly_SzymonRTX/` — `RAPORT_coassembly.md`, `MATERIALS_AND_METHODS.md`
- `/mnt/project-files/hts_assembly/subsampling/` — `subsampling_metrics.tsv`, `README.md`
- `/mnt/project-files/hts_assembly/pilot_SzymonRTX/` — raport pilota, QUAST, komendy, configi
- `/mnt/project-files/hts_assembly/provenance/` — wersje narzędzi, środowiska conda, skrypty

## Obrazy grafów (Bandage 0.9.0)
`/home/szymon/hts_pilot/bandage_png/pilot_hecatomb_graph.png` (205 325 B) i `full_coassembly_graph.png` (870 113 B), oba `--height 2000 --colour depth`.

## Porównanie z publikacją
`/mnt/project-files/hts_assembly/coassembly_SzymonRTX/POROWNANIE_z_publikacja.md` — zestawienie naszego złożenia z plikami autorów z Zenodo 10.5281/zenodo.8137197. Pliki referencyjne autorów dla dalszych etapów (`phables/`, `phamb/`) są w tym samym archiwum `Wastewater.zip`.
