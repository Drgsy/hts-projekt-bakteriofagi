# HTS — projekt bakteriofagi: etap Assembly

Replikacja etapu złożenia (assembly) z publikacji **Phables** (Mallawaarachchi i in., 2023, *Bioinformatics*, doi: [10.1093/bioinformatics/btad586](https://doi.org/10.1093/bioinformatics/btad586)) dla zestawu **Wastewater**, BioProject **PRJNA434744**: 18 par odczytów Illumina MiSeq (SRR6872420–SRR6872437), łącznie 16 849 221 par.

Autor: Szymon (GitHub: [@Drgsy](https://github.com/Drgsy)).

## Wynik w skrócie

Wspólne złożenie (co-assembly) wszystkich 18 bibliotek narzędziem **Hecatomb 1.0.1** z parametrami domyślnymi, jak w publikacji:

| metryka | nasze | autorzy (Zenodo 8137197) | różnica |
|---|---|---|---|
| kontigi | 21 755 | 22 035 | −1,3% |
| długość całkowita | 51 996 593 bp | 52 434 325 bp | −0,8% |
| N50 | 3 007 bp | 2 975 bp | +1,1% |
| najdłuższy kontig | 54 957 bp | 54 957 bp | identyczny |
| GC | 42,10% | 42,13% | −0,03 pkt |
| kontigi kołowe | 217 | 229 | −5,2% |
| segmenty / połączenia w GFA | 21 803 / 727 | 22 081 / 559 | — |

Przebieg: 25 h 15 min 31 s, szczyt pamięci 68,0 GiB, 190/190 reguł Snakemake, kod wyjścia 0 (12 wątków, 78 GB RAM w WSL2).

## Wnioski

1. **Replikacja się udała.** Liczba kontigów, długość, N50 i GC mieszczą się w ~1% od wyniku autorów, a najdłuższy kontig (54 957 bp) jest bit w bit identyczny z kontigiem autorów (md5 sekwencji `1a339cef085ab65670d9337a75804406`). Pozostałe różnice mieszczą się w granicach niedeterminizmu Flye (inna maszyna i liczba wątków).
2. **Pulowanie bibliotek daje ciągłość, głębokość jednej próbki — nie.** Na próbce pilotażowej SRR6872432 (metaSPAdes 3.15.5, podzbiory 25/50/100%) długość złożenia rośnie prawie liniowo z głębokością (9,2 / 15,0 / 24,2 Mb), ale N50 prawie stoi w miejscu (918 / 957 / 999 bp). Co-assembly 18 próbek ma N50 3 007 bp.
3. **Hecatomb vs metaSPAdes na jednej próbce:** Hecatomb 4 070 kontigów / 8,26 Mb / N50 2 194 bp; metaSPAdes 24 511 kontigów / 24,16 Mb / N50 999 bp (QUAST, `--min-contig 500`). Część różnicy wynika z tego, że Hecatomb odcina kontigi poniżej 1 000 bp.
4. **Wąskim gardłem jest preprocessing (fastp), nie assembler:** średnio 1 h 17 min na próbkę; wszystkie 18 złożeń MEGAHIT zajęło 58 min, a Flye 18 min 23 s.
5. **Zawartość odczytów ludzkich jest bardzo nierówna:** z 16 849 221 par po fastp zostało 92,1%, a po usunięciu odczytów ludzkich 85,8%; SRR6872433 traci 74% par, dwanaście próbek mniej niż 1%.

Szczegóły i uzasadnienia decyzji: [`00_dokumenty/02_KROK_PO_KROKU.md`](00_dokumenty/02_KROK_PO_KROKU.md).

## Dla kolejnych etapów

**Quality Check** — kontigi i graf co-assembly:
- [Google Drive](https://drive.google.com/drive/folders/1rzjFLIhP-RjYngFHhcslJC_h2jiJCkJR), katalog `assembly/`: `assembly.fasta`, `assembly_graph.gfa`, `assembly_info.txt`
- punkt odniesienia: metryki QUAST w [`00_dokumenty/01_RAPORT_zlozenia.md`](00_dokumenty/01_RAPORT_zlozenia.md) i wynik autorów w [`00_dokumenty/03_POROWNANIE_z_publikacja.md`](00_dokumenty/03_POROWNANIE_z_publikacja.md)

**Data Analysis** — graf i pasujące odczyty:
- graf: ten sam `assembly/assembly_graph.gfa`
- odczyty surowe (jak u autorów Phables): `bash 06_dane/pobierz_surowe_ENA.sh` — pobiera 36 plików z ENA i sprawdza md5
- odczyty po preprocessingu Hecatomb: Google Drive, 72 pliki `.fastq.gz`

Po pobraniu z Drive: `md5sum -c MD5SUMS`. Szczegółowy opis plików: [`00_dokumenty/05_PRZEKAZANIE.md`](00_dokumenty/05_PRZEKAZANIE.md) i [`06_dane/README.md`](06_dane/README.md).

**Znane pułapki:**
- **Nierówny udział odczytów ludzkich.** SRR6872433 traci 74% par (zostaje 148 529), SRR6872435 35,8%, SRR6872420 32,3%, a dwanaście próbek mniej niż 1%. Normalizacja pokrycia per próbka musi uwzględniać [`01_tabele/preprocessing_per_sample.tsv`](01_tabele/preprocessing_per_sample.tsv), inaczej te próbki wyglądają na sztucznie puste.
- **Odczyty znormalizowane (`*.norm.fastq`) nie nadają się do liczenia pokrycia** — normalizacja k-merów spłaszcza liczebności. Dlatego nie są udostępnione, mimo że to one trafiły do MEGAHIT.
- **Hecatomb odcina kontigi krótsze niż 1 000 bp** (`CONTIG_MINLENGTH`), co trzeba brać pod uwagę przy porównaniu z metaSPAdes.
- **Nazwy kontigów różnią się od nazw u autorów** (Flye numeruje je po swojemu), więc porównania z plikami z Zenodo trzeba robić po sekwencji, nie po nazwie.
- **Wersje mają znaczenie:** Hecatomb 1.0.1 wymaga Pythona 3.10 i snakemake 7 (z nowszymi nie działa); SPAdes 3.15.5 i QUAST wymagają Pythona ≤ 3.10.

## Zawartość repozytorium

| katalog | co zawiera |
|---|---|
| [`00_INDEX.md`](00_INDEX.md) | spis wyników etapu Assembly |
| [`00_dokumenty/`](00_dokumenty/) | raport złożenia, krok po kroku, porównanie z publikacją, Materials and Methods (PL/EN), przekazanie dla zespołów, raport pilota |
| [`01_tabele/`](01_tabele/) | metryki złożeń i podzbiorów, przeżywalność odczytów per próbka, manifest przebiegów z ENA |
| [`02_qc_surowych_odczytow/`](02_qc_surowych_odczytow/) | MultiQC/FastQC dla 36 plików, statystyki seqkit, kontrolny raport fastp |
| [`03_provenance/`](03_provenance/) | wersje narzędzi, środowiska conda, configi Hecatomb, skrypty |
| [`04_quast/`](04_quast/) | raporty QUAST: pilot metaSPAdes 25/50%, simPhage metaSPAdes |
| [`05_hecatomb_hpc_package/`](05_hecatomb_hpc_package/) | paczka do uruchomienia Hecatomb na większej maszynie |
| [`06_dane/`](06_dane/) | skrypt pobierania surowych odczytów z ENA z weryfikacją md5 oraz opis danych na Google Drive |

Raport MultiQC (`02_qc_surowych_odczytow/multiqc_report.html`) i raporty QUAST (`report.html`) otwiera się lokalnie w przeglądarce po pobraniu repozytorium.

## Duże dane (poza repozytorium)

Pliki FASTA, GFA i FASTQ nie są w repozytorium. Szczegóły: [`06_dane/README.md`](06_dane/README.md).

- **Surowe odczyty** (36 plików, ok. 7 GB) są publiczne w ENA/SRA. Pobiera się je skryptem [`06_dane/pobierz_surowe_ENA.sh`](06_dane/pobierz_surowe_ENA.sh), który sprawdza sumy md5 podane przez ENA.
- **Odczyty po preprocessingu Hecatomb (spakowane), kontigi (FASTA) i graf złożenia (GFA) co-assembly** są na Google Drive: **[folder z danymi](https://drive.google.com/drive/folders/1rzjFLIhP-RjYngFHhcslJC_h2jiJCkJR)** (5,5 GB). Sumy md5 w pliku `MD5SUMS` w tym folderze.

Pliki autorów do porównania: Zenodo, doi [10.5281/zenodo.8137197](https://doi.org/10.5281/zenodo.8137197) (`Wastewater.zip`).

## Narzędzia

Hecatomb 1.0.1, metaSPAdes 3.15.5, QUAST 5.3.0, fastp 0.23.2, FastQC + MultiQC, seqkit, Bandage 0.9.0. Pełne wersje: [`03_provenance/tool_versions.txt`](03_provenance/tool_versions.txt) i [`03_provenance/tool_versions_stacja_robocza_pilot.txt`](03_provenance/tool_versions_stacja_robocza_pilot.txt).
