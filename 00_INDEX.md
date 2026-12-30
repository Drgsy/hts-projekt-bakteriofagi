# Wyniki etapu Assembly — PRJNA434744 (Wastewater)

Wyniki są w dwóch miejscach, bo duże pliki nie mieszczą się w repozytorium:

- **Tutaj** są dokumenty, tabele, raporty QC i provenance — wszystko, co się czyta.
- **Dane** (FASTA, GFA, FASTQ): złożenie co-assembly i odczyty po preprocessingu są na [Google Drive](https://drive.google.com/drive/folders/1rzjFLIhP-RjYngFHhcslJC_h2jiJCkJR), a surowe odczyty w ENA (skrypt `06_dane/pobierz_surowe_ENA.sh`). Opis: `06_dane/README.md`.

## 00_dokumenty
| plik | co zawiera |
|---|---|
| `01_RAPORT_zlozenia.md` | raport złożenia: przebieg, czasy, pamięć, pełne metryki QUAST, porównanie z pilotem |
| `02_KROK_PO_KROKU.md` | co zrobiliśmy i dlaczego, decyzja po decyzji, z uzasadnieniami i tym, czego świadomie nie robiliśmy |
| `03_POROWNANIE_z_publikacja.md` | zestawienie z wynikiem autorów Phables (Zenodo 10.5281/zenodo.8137197) |
| `04_MATERIALS_AND_METHODS.md` | gotowy tekst metodyki, po polsku i po angielsku |
| `05_PRZEKAZANIE.md` | co i gdzie dostaje Quality Check i Data Analysis, ze ścieżkami |
| `06_RAPORT_pilot.md` | raport pilota na jednej próbce (Hecatomb vs metaSPAdes) |

## 01_tabele
| plik | co zawiera |
|---|---|
| `subsampling_metrics.tsv` | metryki wszystkich złożeń: metaSPAdes 100/50/25%, Hecatomb pilot, co-assembly |
| `README_podzbiory.md` | opis podzbiorów i interpretacja krzywej głębokości |
| `preprocessing_per_sample.tsv` | przeżywalność odczytów per próbka: fastp i usuwanie odczytów ludzkich |
| `run_manifest.tsv`, `samples.tsv`, `ena_filereport.tsv` | lista 18 przebiegów z ENA i wejście dla Hecatomb |
| `quast_pilot.tsv` | QUAST pilota |

## 02_qc_surowych_odczytow
Raport MultiQC z FastQC dla wszystkich 36 plików (`multiqc_report.html` + dane źródłowe), `raw_qc.tsv`, `seqkit_raw_stats.tsv`, oraz kontrolny raport fastp dla SRR6872432.

## 03_provenance
Wersje narzędzi (chmura i stacja robocza), środowiska conda, configi Hecatomb (nasz oraz domyślny 1.0.1 do porównania), skrypty pobierania i uruchomienia, komendy pilota.

## Najważniejsze liczby

| | co-assembly 18 próbek | pilot (1 próbka, Hecatomb) | autorzy publikacji |
|---|---|---|---|
| kontigi | 21 755 | 4 070 | 22 035 |
| długość | 51 996 593 bp | 8 264 834 bp | 52 434 325 bp |
| N50 | 3 007 bp | 2 194 bp | 2 975 bp |
| najdłuższy | 54 957 bp | 15 411 bp | 54 957 bp |
| GC | 42,10% | 45,88% | 42,13% |

Przebieg: 25 h 15 min 31 s, szczyt 68,0 GiB, 190/190 reguł, kod wyjścia 0.
Najdłuższy kontig jest bit w bit identyczny z kontigiem autorów (md5 `1a339cef085ab65670d9337a75804406`).
