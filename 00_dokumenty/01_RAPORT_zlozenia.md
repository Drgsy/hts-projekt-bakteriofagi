# Hecatomb 1.0.1 — co-assembly PRJNA434744 (18 próbek)

## Przebieg
- Maszyna: SzymonRTX, WSL2 Ubuntu, 12 wątków / 78 GB RAM (limit `.wslconfig`: memory=80GB, processors=12, swap=16GB)
- Start: pon. 28.12.2026 15:08 CET, koniec: wt. 29.12.2026 16:23 CET
- Czas: **25:15:31** (`/usr/bin/time -v`), szczyt RSS **71 349 312 kB = 68,0 GiB**, średnio 1115% CPU, exit 0
- Snakemake: 190/190 kroków, zero nieudanych reguł, zero ponowień, log bez błędów
  (grep `Error in rule|Exception|Killed|No space|MemoryError` → 0 trafień; ostatnia linia: „Hecatomb finished successfully!")

## Dane wejściowe
- BioProject PRJNA434744, 18 par (SRR6872420–SRR6872437), 16 849 221 par odczytów
- Liczby odczytów zweryfikowane plik po pliku względem raportu ENA — wszystkie zgodne
- Pobranie: `sra-pub-run-odp.s3.amazonaws.com` → `fasterq-dump --split-files` → `pigz`
- `samples.tsv`: 3 kolumny (nazwa = akcesja SRR, bezwzględne ścieżki R1/R2)
- `hecatomb.config.yaml`: parametry analityczne **domyślne dla Hecatomb 1.0.1**, zmienione tylko zasoby
  (Big/Medium/SmallJobCpu = 12, Big/Medium/SmallJobMem = 72000), `--host human`

## Komenda
```
micromamba run -n hecatomb hecatomb run \
  --reads samples.tsv --configfile hecatomb.config.yaml \
  --threads 12 --results hecatomb_out --host human \
  --snake=-p --snake=hecatomb_out/RESULTS/assembly.fasta
```

## Rozkład czasu
| etap | czas |
|---|---|
| fastp (18 próbek) | 83 239 s czasu reguł, śr. 1 h 17 min na próbkę — główne wąskie gardło |
| MEGAHIT (18 próbek, per-sample) | 3 469 s łącznie (58 min) |
| unmapped_read_rescue_assembly | 4 min 44 s |
| Flye (population assembly) | 18 min 23 s, szczyt 15,2 GB RSS |

Szczyt 68 GiB pochodzi z etapów preprocessingu i normalizacji k-merów, nie z Flye. Swap nie był użyty.

## Wyniki
`hecatomb_out/RESULTS/assembly.fasta` — 53 167 428 B, **21 755 kontigów, 51 996 593 bp**, min 496 bp, max 54 957 bp, N50 3 007, GC 42,10%

QUAST (`--min-contig 500`):

| metryka | wartość |
|---|---|
| kontigi ≥0 bp | 21 755 |
| ≥1 000 bp | 21 578 |
| ≥5 000 bp | 2 173 |
| ≥10 000 bp | 465 |
| ≥25 000 bp | 33 |
| ≥50 000 bp | 1 |
| długość całkowita | 51 996 097 bp |
| największy kontig | 54 957 bp |
| N50 / N90 | 3 007 / 1 122 |
| auN | 5 305,3 |
| L50 / L90 | 4 079 / 16 776 |
| GC | 42,10% |
| N na 100 kbp | 0,19 |

### Porównanie z pilotem (jedna próbka, ten sam Hecatomb, min-contig 500)
| | pilot SRR6872432 | co-assembly 18 próbek |
|---|---|---|
| kontigi | 4 070 | 21 755 |
| długość | 8 264 834 bp | 51 996 097 bp |
| N50 | 2 194 | 3 007 |
| największy | 15 411 bp | 54 957 bp |
| GC | 45,88% | 42,10% |

Pulowanie 18 przebiegów dało 6,3× więcej sekwencji, 5,3× więcej kontigów, N50 wyższe o 37% i 3,6× dłuższy najdłuższy kontig.

## Pliki do przekazania (na SzymonRTX, `~/hts_full/`)
- **Quality Check (FASTA + GFA):** `hecatomb_out/RESULTS/assembly.fasta` (53 167 428 B) oraz `hecatomb_out/PROCESSING/ASSEMBLY/CONTIG_DICTIONARY/FLYE/assembly_graph.gfa` (52 491 033 B)
- **Data Analysis (GFA + pasujące FASTQ):** ten sam `assembly_graph.gfa` oraz `reads/SRR68724**_R1/_R2.fastq.gz` (36 plików, 6,6 GB)
- Obok grafu: `assembly_info.txt`, `assembly_graph.gv`, `flye.log`, `contig_dictionary.stats`
- Provenance: `samples.tsv`, `hecatomb.config.yaml`, `10_download_all.sh`, `11_run_coassembly.sh`, `logs/`, `hecatomb_out/BENCHMARKS/`, `quast_out/`

Pilot pozostaje nietknięty w `~/hts_pilot/`. Na pełnym zestawie nie uruchamiano metaSPAdes — to pozostaje porównaniem pilotażowym, zgodnie z metodyką publikacji (Hecatomb dla danych rzeczywistych, metaSPAdes dla simPhage).
