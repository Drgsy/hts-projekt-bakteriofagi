# Materials and Methods — Data Quality & Assembly (PRJNA434744)

Wersja robocza etapu Assembly. Liczby pochodzą z faktycznie wykonanych przebiegów; wszystko, czego nie zmierzono, jest oznaczone jako niepoliczone.

---

## PL

### Dane
Analizowano publiczny zestaw Wastewater virome, BioProject **PRJNA434744** (NCBI SRA), złożony z 18 bibliotek Illumina MiSeq w trybie paired-end (SRR6872420–SRR6872437, strategia WGA, źródło METAGENOMIC), łącznie **16 849 221 par odczytów**. Listę przebiegów i liczby odczytów pobrano z API raportów plikowych ENA (`filereport?accession=PRJNA434744&result=read_run`), a pliki `.sra` z publicznego kopii AWS Open Data (`sra-pub-run-odp.s3.amazonaws.com`), rozpakowane `fasterq-dump` (sra-tools 3.4.1, `--split-files`) i skompresowane `pigz`. Liczbę odczytów w każdym z 36 plików FASTQ zweryfikowano programem `seqkit stats` względem wartości z ENA — wszystkie 18 par były zgodne.

### Kontrola jakości surowych odczytów
Surowe odczyty oceniono programem **FastQC 0.12.1**, a raporty zbiorczo podsumowano w **MultiQC 1.35**. Statystyki długości i liczby odczytów policzono programem **SeqKit 2.14.0**. Na jednej próbce (SRR6872432) wykonano dodatkowo kontrolny przebieg **fastp 1.4.0** w celu oszacowania udziału odczytów odrzucanych przez filtrację jakościową.

### Co-assembly (Hecatomb 1.0.1)
Zgodnie z metodyką publikacji Phables (Mallawaarachchi et al., *Bioinformatics* 2023, doi:10.1093/bioinformatics/btad586) wszystkie 18 bibliotek złożono wspólnie programem **Hecatomb 1.0.1** (snakemake-minimal 7.8.5, Python 3.10.22, micromamba 2.10.0), uruchomionym jako:

```
hecatomb run --reads samples.tsv --configfile hecatomb.config.yaml \
             --threads 12 --results hecatomb_out --host human
```

`samples.tsv` miał trzy kolumny (nazwa próbki = akcesja SRR, bezwzględne ścieżki R1 i R2), co w Hecatomb 1.0.1 włącza domyślny tryb paired-end. **Wszystkie parametry analityczne pozostawiono domyślne** dla tej wersji (m.in. `CONTIG_MINLENGTH: 1000`); zmieniono wyłącznie limity zasobów (`BigJobCpu/MediumJobCpu/SmallJobCpu = 12`, `BigJobMem/MediumJobMem/SmallJobMem = 72000` MB). Potok wykonał kolejno: przycinanie i filtrację jakościową (**fastp 0.23.2**, z dołączoną listą adapterów i zanieczyszczeń wektorowych Hecatomb, deduplikacją `--dedup`), usunięcie odczytów gospodarza przez mapowanie na indeks genomu ludzkiego (**minimap2 2.31**, `--host human`), naprawę i scalenie par (**BBMap 38.90**), normalizację pokrycia k-merów (bbnorm), złożenie każdej próbki osobno (**MEGAHIT 1.2.9**), ratunkowe złożenie odczytów niezmapowanych oraz wspólne złożenie populacyjne scalonych kontigów (**Flye 2.7.1-b1590**), zakończone przeformatowaniem kontigów i zbudowaniem grafu złożenia.

Przebieg wykonano na stacji roboczej z procesorem AMD Ryzen 7 9850X3D (8 rdzeni / 16 wątków) i 128 GB RAM, w środowisku WSL2 (Ubuntu) z przydziałem 80 GB RAM i 12 wątków. Wykonały się wszystkie **190 ze 190 reguł snakemake** (kod wyjścia 0, brak ponowień). Czas całkowity wyniósł **25 h 15 min 31 s**, szczytowe zużycie pamięci **68,0 GiB** (`/usr/bin/time -v`), średnie obciążenie 1115% CPU. Etapem dominującym była filtracja fastp (średnio 1 h 17 min na próbkę), podczas gdy wszystkie złożenia MEGAHIT zajęły łącznie 58 min, a złożenie populacyjne Flye 18 min 23 s (szczyt 15,2 GB RAM).

### Porównanie assemblerów i wpływ głębokości sekwencjonowania
Jedną bibliotekę (**SRR6872432**, próbka nierozcieńczona WW_undil_A, 984 248 par) wybrano do analizy dodatkowej. Te same odczyty złożono niezależnie programem **Hecatomb 1.0.1** oraz **metaSPAdes (SPAdes 3.15.5, `spades.py --meta`)**, z identycznym wejściem. Wpływ głębokości zbadano, losując z tej samej biblioteki podzbiory par odczytów programem **SeqKit 2.14.0** (`seqkit sample -p 0.50 -s 42` i `-p 0.25 -s 42`, ten sam ziarno 42 dla R1 i R2), co dało 491 937 i 245 906 par. Synchronizację par potwierdzono, porównując sumy md5 posortowanych list identyfikatorów odczytów w plikach R1 i R2 dla każdej frakcji. Podzbiory złożono programem metaSPAdes z parametrami identycznymi jak dla pełnej biblioteki; różniło je wyłącznie wejście.

Wszystkie trzy złożenia metaSPAdes wykonano komendą `spades.py --meta -1 <R1> -2 <R2> -o <katalog> -t 8 -m 48` (SPAdes 3.15.5, k = 21, 33, 55); jedyną różnicą było wejście. Czasy i szczyty pamięci (`/usr/bin/time -v`) wyniosły odpowiednio 1 h 03 min 35 s / 31,9 GiB (100%), 23 min 40 s / 11,9 GiB (50%) i 5 min 40 s / 2,4 GiB (25%).

Według QUAST (`--min-contig 500`) długość złożenia skalowała się niemal liniowo z głębokością (24 160 288 / 14 987 253 / 9 195 285 bp dla 100 / 50 / 25%), natomiast ciągłość pozostała praktycznie niezmieniona: N50 wyniosło 999 / 957 / 918 bp, N90 542 / 537 / 534 bp, a najdłuższy kontig 17 495 / 18 284 / 14 837 bp. Liczba kontigów ≥5 000 bp rosła z głębokością (66 / 145 / 276), podobnie jak ≥10 000 bp (4 / 8 / 23). Udział GC malał wraz ze wzrostem głębokości (44,51 / 43,98 / 43,44%), co odpowiada stopniowemu odzyskiwaniu nisko pokrytych fragmentów bogatych w AT. Oznacza to, że w badanym zakresie głębokości dodatkowe odczyty zwiększają przede wszystkim liczbę odzyskanych fragmentów o niskiej liczebności, a nie długość kontigów; wyraźny wzrost ciągłości dało dopiero wspólne złożenie 18 bibliotek (N50 3 007 bp).

### Ocena złożeń
Złożenia oceniono programem **QUAST 5.3.0** z progiem `--min-contig 500` oraz `seqkit stats -a`. Grafy złożenia (GFA) wizualizowano w programie **Bandage 0.9.0** w trybie bezokienkowym (`QT_QPA_PLATFORM=offscreen`, `Bandage image --height 2000 --colour depth`).

### Wyniki złożenia wspólnego
Wspólne złożenie 18 bibliotek dało **21 755 kontigów o łącznej długości 51 996 593 bp** (N50 = 3 007 bp, najdłuższy kontig 54 957 bp, GC 42,10%, min. 496 bp). Według QUAST (`--min-contig 500`) 21 578 kontigów miało ≥1 000 bp, 2 173 ≥5 000 bp, 465 ≥10 000 bp, 33 ≥25 000 bp i 1 ≥50 000 bp (auN 5 305,3; L50 4 079; L90 16 776; 0,19 N na 100 kbp). Dla porównania złożenie pojedynczej biblioteki SRR6872432 tym samym programem dało 4 070 kontigów o łącznej długości 8 264 834 bp (N50 2 194 bp, najdłuższy 15 411 bp), czyli wspólne złożenie dało 6,3-krotnie więcej sekwencji i o 37% wyższe N50.

### Dostępność danych i powtarzalność
Zapisano: `samples.tsv`, pliki konfiguracyjne Hecatomb, skrypty pobierania i uruchomienia, pełne logi snakemake, katalog `BENCHMARKS/` z czasami każdej reguły, pomiary `/usr/bin/time -v`, wersje wszystkich narzędzi (w tym wersje pinowane w środowiskach reguł Hecatomb) oraz raporty QUAST. Produkty przekazywane dalej to `RESULTS/assembly.fasta` oraz graf `PROCESSING/ASSEMBLY/CONTIG_DICTIONARY/FLYE/assembly_graph.gfa`.

---

## EN

### Data
We analysed the public wastewater virome dataset **PRJNA434744** (NCBI SRA): 18 paired-end Illumina MiSeq libraries (SRR6872420–SRR6872437; WGA strategy, METAGENOMIC source) totalling **16,849,221 read pairs**. Run accessions and read counts were retrieved from the ENA file-report API; `.sra` objects were obtained from the AWS Open Data mirror of the SRA, converted with `fasterq-dump` (sra-tools 3.4.1, `--split-files`) and compressed with `pigz`. Read counts of all 36 FASTQ files were verified against ENA with `seqkit stats`; all 18 pairs matched.

### Raw-read quality control
Raw reads were assessed with **FastQC 0.12.1** and aggregated with **MultiQC 1.35**; read-length and count statistics were computed with **SeqKit 2.14.0**. A control **fastp 1.4.0** run on one library (SRR6872432) was used to estimate the fraction of reads removed by quality filtering.

### Co-assembly with Hecatomb 1.0.1
Following the methodology of Phables (Mallawaarachchi et al., *Bioinformatics* 2023, doi:10.1093/bioinformatics/btad586), all 18 libraries were co-assembled with **Hecatomb 1.0.1** (snakemake-minimal 7.8.5, Python 3.10.22) using `hecatomb run --reads samples.tsv --configfile hecatomb.config.yaml --threads 12 --results hecatomb_out --host human`. The three-column `samples.tsv` (sample name = SRR accession, absolute R1 and R2 paths) selects Hecatomb's default paired-end mode. **All analysis parameters were left at their defaults** for this version (including `CONTIG_MINLENGTH: 1000`); only resource limits were changed (Big/Medium/SmallJobCpu = 12; Big/Medium/SmallJobMem = 72,000 MB). The pipeline performed quality trimming and filtering (**fastp 0.23.2** with Hecatomb's bundled adapter and vector-contaminant set and `--dedup`), host removal by mapping to a human genome index (**minimap2 2.31**), read repair and merging (**BBMap 38.90**), k-mer coverage normalisation, per-sample assembly (**MEGAHIT 1.2.9**), rescue assembly of unmapped reads, and a pooled population assembly of the concatenated contigs (**Flye 2.7.1-b1590**), followed by contig reformatting and assembly-graph construction.

The run was executed on a workstation with an AMD Ryzen 7 9850X3D (8 cores / 16 threads) and 128 GB RAM under WSL2 (Ubuntu) configured with 80 GB RAM and 12 threads. All **190 of 190 snakemake rules completed** (exit status 0, no retries) in **25 h 15 min 31 s** with a peak resident set size of **68.0 GiB** (`/usr/bin/time -v`) and 1115% average CPU utilisation. fastp filtering dominated the runtime (mean 1 h 17 min per library), whereas all 18 MEGAHIT assemblies took 58 min in total and the Flye population assembly 18 min 23 s (peak 15.2 GB).

### Assembler comparison and sequencing-depth subsampling
One library (**SRR6872432**, undiluted sample WW_undil_A, 984,248 pairs) was selected for additional analysis and assembled independently with **Hecatomb 1.0.1** and with **metaSPAdes (SPAdes 3.15.5, `spades.py --meta`)** from identical input. To assess the effect of sequencing depth, read pairs were randomly subsampled from the same library with **SeqKit 2.14.0** (`seqkit sample -p 0.50 -s 42` and `-p 0.25 -s 42`; the same seed applied to R1 and R2), yielding 491,937 and 245,906 pairs. Pairing was confirmed by comparing md5 checksums of the sorted read-identifier lists of R1 and R2 for each fraction. Subsets were assembled with metaSPAdes using parameters identical to the full library, the input files being the only difference.

All three metaSPAdes assemblies were run as `spades.py --meta -1 <R1> -2 <R2> -o <dir> -t 8 -m 48` (SPAdes 3.15.5, k = 21, 33, 55), the input files being the only difference. Runtimes and peak resident set sizes (`/usr/bin/time -v`) were 1 h 03 min 35 s / 31.9 GiB (100%), 23 min 40 s / 11.9 GiB (50%) and 5 min 40 s / 2.4 GiB (25%).

By QUAST (`--min-contig 500`), assembly size scaled almost linearly with depth (24,160,288 / 14,987,253 / 9,195,285 bp for 100 / 50 / 25%), whereas contiguity was essentially unchanged: N50 was 999 / 957 / 918 bp, N90 542 / 537 / 534 bp, and the largest contig 17,495 / 18,284 / 14,837 bp. The number of contigs >=5,000 bp increased with depth (66 / 145 / 276), as did those >=10,000 bp (4 / 8 / 23). GC content decreased with increasing depth (44.51 / 43.98 / 43.44%), consistent with the progressive recovery of low-coverage AT-rich fragments. Within this depth range, therefore, additional reads mainly increase the number of recovered low-abundance fragments rather than contig length; a clear gain in contiguity was obtained only by co-assembling the 18 libraries (N50 3,007 bp).

### Assembly evaluation
Assemblies were evaluated with **QUAST 5.3.0** (`--min-contig 500`) and `seqkit stats -a`. Assembly graphs (GFA) were visualised with **Bandage 0.9.0** in headless mode (`QT_QPA_PLATFORM=offscreen`, `Bandage image --height 2000 --colour depth`).

### Co-assembly results
The co-assembly of all 18 libraries yielded **21,755 contigs totalling 51,996,593 bp** (N50 = 3,007 bp; longest contig 54,957 bp; GC 42.10%; minimum 496 bp). QUAST (`--min-contig 500`) reported 21,578 contigs ≥1,000 bp, 2,173 ≥5,000 bp, 465 ≥10,000 bp, 33 ≥25,000 bp and 1 ≥50,000 bp (auN 5,305.3; L50 4,079; L90 16,776; 0.19 N's per 100 kbp). By comparison, assembling the single library SRR6872432 with the same pipeline produced 4,070 contigs totalling 8,264,834 bp (N50 2,194 bp; longest 15,411 bp), i.e. the co-assembly recovered 6.3× more sequence with a 37% higher N50.

### Data availability and reproducibility
Retained for reproducibility: `samples.tsv`, Hecatomb configuration files, download and run scripts, complete snakemake logs, the `BENCHMARKS/` directory with per-rule timings, `/usr/bin/time -v` measurements, versions of all tools (including those pinned inside Hecatomb's per-rule environments) and QUAST reports. The artefacts handed to downstream stages are `RESULTS/assembly.fasta` and `PROCESSING/ASSEMBLY/CONTIG_DICTIONARY/FLYE/assembly_graph.gfa`.
