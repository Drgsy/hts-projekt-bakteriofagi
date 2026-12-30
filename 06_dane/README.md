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

## 2. Odczyty po preprocessingu, kontigi i graf — Google Drive

Odtworzenie odczytów po preprocessingu to ok. 25 h Hecatomb, dlatego są udostępnione gotowe:

**[Folder na Google Drive](https://drive.google.com/drive/folders/1rzjFLIhP-RjYngFHhcslJC_h2jiJCkJR)** — 5,5 GB, 78 plików:

| zawartość | opis |
|---|---|
| odczyty po preprocessingu Hecatomb, 72 archiwa `.fastq.gz` | 18 próbek × (`R1`, `R2` + dwa pliki `singletons`); wyjście reguły `nonhost_read_combine`: po fastp, po usunięciu odczytów ludzkich i naprawie par, **przed** normalizacją k-merów. 16 GB po rozpakowaniu |
| `assembly/` | `assembly.fasta` (21 755 kontigów), `assembly_graph.gfa` i `assembly_info.txt` z co-assembly 18 próbek (Flye w Hecatomb 1.0.1), razem 102 MB |
| `MD5SUMS` | sumy md5 wszystkich plików w folderze |
| `README.md` | opis zawartości dla odbiorców |

Po pobraniu: `md5sum -c MD5SUMS`.

Odczytów znormalizowanych (`*.norm.fastq`) celowo nie ma: mają spłaszczone liczebności i nie nadają się do liczenia pokrycia. Złożenia pilotażowe (SRR6872432) nie są udostępnione jako pliki; ich metryki są w `01_tabele/`, a raporty QUAST w `04_quast/`.
