# Dane: skąd je wziąć

## 1. Surowe odczyty — ENA (publiczne)

18 przebiegów PRJNA434744, 36 plików FASTQ.gz, ok. 7 GB. Nie trzymamy ich nigdzie, bo są w ENA/SRA.

```
bash 06_dane/pobierz_surowe_ENA.sh reads_raw
```

Skrypt pobiera pliki z `ftp.sra.ebi.ac.uk` po HTTPS, sprawdza je `md5sum -c` względem sum podanych przez ENA i tworzy nazwy `<SRR>_R1/_R2.fastq.gz`, jak w `03_provenance/samples_pilot.tsv` i configu Hecatomb.

- `ena_fastq_md5.tsv` — raport ENA Portal API (`filereport`, pobrany 2026-12-30): akcesja, md5, rozmiary, adresy, liczba odczytów
- `md5_raw_ena.txt` — te same sumy w formacie `md5sum -c`

Liczby odczytów z tego raportu zgadzają się z `01_tabele/ena_filereport.tsv` dla wszystkich 18 przebiegów. Nasze własne kopie pochodzą z lustra NCBI SRA (`fasterq-dump`), więc mają inne md5 niż pliki ENA, ale te same odczyty.

## 2. Odczyty po preprocessingu, kontigi i grafy — Google Drive

Odtworzenie odczytów po preprocessingu to ok. 25 h Hecatomb, dlatego są udostępnione gotowe:

**Link: _(do uzupełnienia)_**

| na Drive | zawartość | źródło na SzymonRTX |
|---|---|---|
| `01_coassembly_18samples/` | `assembly.fasta` (21 755 kontigów) i `assembly_graph.gfa` co-assembly, z `assembly_info.txt`, `flye.log` | `/home/szymon/hts_WYNIKI/01_coassembly_18samples/` |
| `02_pilot_SRR6872432/` | złożenia pilotażowe: Hecatomb i metaSPAdes 100/50/25% | `/home/szymon/hts_WYNIKI/02_pilot_SRR6872432/` |
| `04_reads_preprocessed/` | 72 pliki po preprocessingu Hecatomb (`<SRR>_R{1,2}.all.fastq` + `singletons`), po fastp i usunięciu odczytów ludzkich, przed normalizacją k-merów | `/home/szymon/hts_WYNIKI/04_reads_preprocessed/` |
| `md5_drive.txt` | sumy md5 wszystkich plików powyżej | — |

Weryfikacja po pobraniu z Drive: `md5sum -c md5_drive.txt`.
