# Przekazanie wyników etapu Assembly

Duże pliki (FASTA, GFA, FASTQ) nie są w repozytorium:
- złożenie co-assembly i odczyty po preprocessingu są w **[folderze na Google Drive](https://drive.google.com/drive/folders/1rzjFLIhP-RjYngFHhcslJC_h2jiJCkJR)** (sumy md5 w `MD5SUMS`),
- surowe odczyty pobiera się z ENA skryptem [`06_dane/pobierz_surowe_ENA.sh`](../06_dane/pobierz_surowe_ENA.sh).

Szczegóły: [`06_dane/README.md`](../06_dane/README.md). Ścieżki typu `hecatomb_out/...` są względne wobec katalogu wyjściowego Hecatomb.

## Dla zespołu Quality Check — FASTA + GFA

| plik | gdzie | rozmiar |
|---|---|---|
| kontigi co-assembly (18 próbek) | Drive: `assembly/assembly.fasta` (w Hecatomb: `hecatomb_out/RESULTS/assembly.fasta`) | 53 167 428 B |
| graf co-assembly (Flye) | Drive: `assembly/assembly_graph.gfa` (w Hecatomb: `hecatomb_out/PROCESSING/ASSEMBLY/CONTIG_DICTIONARY/FLYE/assembly_graph.gfa`) | 52 491 033 B |
| informacje o kontigach | Drive: `assembly/assembly_info.txt` | — |

Złożenia pilotażowe (Hecatomb i metaSPAdes 100/50/25% dla SRR6872432) nie są udostępnione jako pliki; ich metryki są w `01_tabele/`, raporty QUAST w `04_quast/`, a komendy do odtworzenia w `03_provenance/commands_pilot.sh`.

## Dla zespołu Data Analysis — GFA + pasujące FASTQ

- Graf: Drive `assembly/assembly_graph.gfa`
- Odczyty: dwa zestawy, oba odpowiadają temu grafowi.

**A. Surowe (tak robią autorzy Phables)**
ENA, 36 plików FASTQ.gz, 16 849 221 par: `bash 06_dane/pobierz_surowe_ENA.sh` (weryfikacja md5 z ENA).

**B. Po preprocessingu Hecatomb — ten etap odpowiada grafowi**
Drive, 72 spakowane pliki (18 × 4), 16 GB po rozpakowaniu: `<SRR>_R1.all.fastq`, `<SRR>_R2.all.fastq` oraz `<SRR>_R{1,2}.singletons.fastq` (w Hecatomb: `hecatomb_out/PROCESSING/TMP/p04/`).
To wyjście reguły `nonhost_read_combine`, czyli po fastp, po usunięciu odczytów ludzkich i po naprawie par, ale **przed normalizacją k-merów**. R1 i R2 mają równe liczby rekordów we wszystkich 18 próbkach, a sieroty są odłożone do plików `singletons` (232–1 309 na próbkę na stronę). Pokrycie liczone z tych plików ma sens.

**Czego NIE przekazujemy:** `hecatomb_out/PROCESSING/ASSEMBLY/<SRR>_R{1,2}.norm.fastq` — to odczyty po normalizacji k-merów, które faktycznie trafiły do MEGAHIT. Liczebności są w nich spłaszczone, więc do analizy pokrycia się nie nadają.

Etapy pośrednie (po fastp, a przed usunięciem odczytów gospodarza) zostały przez snakemake posprzątane — `TMP` zawiera tylko `p04`, katalogów `p01`–`p03` już nie ma.

### Liczby odczytów na każdym etapie
Tabela per próbka: `01_tabele/preprocessing_per_sample.tsv` (z plików `PROCESSING/STATS/p01/<SRR>.s1.stats.json`, fastp 0.23.2). Z 16 849 221 par fastp zostawił 15 519 456 (92,1%), a po usunięciu odczytów ludzkich zostało 14 460 030 (85,8% wyjściowych).

**Ważne dla Data Analysis:** udział odczytów ludzkich jest skrajnie nierówny. SRR6872433 stracił 74% par i zostało w nim tylko 148 529 par, SRR6872435 stracił 35,8%, a SRR6872420 32,3%, podczas gdy dwanaście próbek straciło poniżej 1%. Każda normalizacja pokrycia per próbka musi tę tabelę uwzględnić, inaczej te trzy próbki będą wyglądały na sztucznie puste.

## Provenance (w tym repozytorium)

- `01_tabele/` — `run_manifest.tsv`, `samples.tsv`, `ena_filereport.tsv`, `subsampling_metrics.tsv`, `README_podzbiory.md`
- `02_qc_surowych_odczytow/` — FastQC/MultiQC, `raw_qc.tsv`, `seqkit_raw_stats.tsv`
- `00_dokumenty/` — `01_RAPORT_zlozenia.md`, `04_MATERIALS_AND_METHODS.md`, `06_RAPORT_pilot.md`
- `03_provenance/` — wersje narzędzi, środowiska conda, configi, skrypty, komendy pilota
- `04_quast/` — raporty QUAST

## Obrazy grafów (Bandage 0.9.0)
Wykonano `pilot_hecatomb_graph.png` (205 325 B) i `full_coassembly_graph.png` (870 113 B), oba `--height 2000 --colour depth`; nie są dołączone do repozytorium.

## Porównanie z publikacją
`00_dokumenty/03_POROWNANIE_z_publikacja.md` — zestawienie naszego złożenia z plikami autorów z Zenodo 10.5281/zenodo.8137197. Pliki referencyjne autorów dla dalszych etapów (`phables/`, `phamb/`) są w tym samym archiwum `Wastewater.zip`.
