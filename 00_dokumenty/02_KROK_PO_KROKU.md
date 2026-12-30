# Krok po kroku: co zrobiliśmy i dlaczego

Etap Assembly projektu HTS, zestaw Wastewater (BioProject PRJNA434744). Dokument opisuje kolejne decyzje i to, co je uzasadniało. Wszystkie liczby pochodzą z faktycznie wykonanych przebiegów; tam, gdzie coś jest szacunkiem, jest to napisane.

---

## 0. Punkt wyjścia

Zadaniem zespołu było odtworzenie części „data quality i assembly" z publikacji **Phables** (Mallawaarachchi i in., *Bioinformatics* 2023, doi:10.1093/bioinformatics/btad586), na zestawie Wastewater. Z publikacji wynikały trzy twarde wymagania: Hecatomb **1.0.1**, jeden wspólny graf złożenia na zestaw danych, a dla danych symulowanych metaSPAdes z **SPAdes 3.15.5**.

**Dlaczego najpierw czytaliśmy publikację, a nie kod:** wersje narzędzi i tryb uruchomienia (jedno złożenie na zestaw, nie na próbkę) decydują o tym, czy wynik da się w ogóle porównać. Potwierdziliśmy je w pełnym tekście (PMC10563150), a nie z pamięci.

## 1. Ustalenie listy próbek

API raportów plikowych ENA (`filereport?accession=PRJNA434744&result=read_run`) dało 18 przebiegów paired-end: SRR6872420–SRR6872437, strategia WGA, źródło METAGENOMIC, razem 16 849 221 par odczytów.

**Dlaczego ENA, a nie NCBI E-utilities:** `eutils.ncbi.nlm.nih.gov` był zablokowany w środowisku, a ENA zwraca ten sam zestaw przebiegów wraz z liczbami odczytów i sumami md5, które przydały się potem do weryfikacji.

## 2. Pobranie odczytów

`prefetch` nie potrafił rozwiązać akcesji w tym środowisku („connection not found while validating within network system module"), więc pliki `.sra` pobraliśmy z publicznej kopii AWS Open Data (`sra-pub-run-odp.s3.amazonaws.com`), rozpakowali `fasterq-dump --split-files` i spakowali `pigz`.

**Dlaczego weryfikowaliśmy każdy plik:** `seqkit stats` na wszystkich 36 plikach FASTQ porównaliśmy z liczbami z ENA. Wszystkie 18 par się zgadzało. Bez tego kroku urwane pobranie przeszłoby niezauważone i zepsuło złożenie po wielu godzinach liczenia.

## 3. Kontrola jakości surowych odczytów

FastQC 0.12.1 + MultiQC 1.35, statystyki długości SeqKit 2.14.0, plus kontrolny przebieg fastp 1.4.0 na jednej próbce.

**Dlaczego FastQC 0.12.1, a nie nowszy:** FastQC 0.13.0 zmienił nazwę przełącznika wyjścia (`-o` → `--outdir`) i nasze wywołanie przestało działać. Zamiast obchodzić problem, wróciliśmy do wersji zgodnej z dokumentacją, której używa większość publikacji.

## 4. Pilot zamiast od razu pełnego przebiegu

Zmierzyliśmy, że etap fastp w Hecatomb 1.0.1 przerabia około 1 600 odczytów na minutę na 4 rdzeniach — przy 16,85 mln par oznaczało to kilka dni, dłużej niż żyje kontener w chmurze. Dlatego pełny przebieg przeniesiono na mocniejszą maszynę i poprzedzono go pilotem na jednej próbce.

**Dlaczego pilot:** jedna próbka (SRR6872432, nierozcieńczona, 984 248 par) pozwoliła zmierzyć realny czas i zużycie pamięci każdego etapu, zanim zajęliśmy komputer na dobę. Pilot wykazał m.in., że metaSPAdes na pełnej próbce potrzebuje 31,9 GiB — w chmurze z 15 GB RAM padał przy k = 55, co bez pilota wyszłoby dopiero w pełnym przebiegu.

Pilot dał też pierwsze porównanie assemblerów: Hecatomb 4 070 kontigów / 8,26 Mb / N50 2 194 wobec metaSPAdes 24 511 / 24,16 Mb / N50 999. Odnotowaliśmy od razu, że przewaga Hecatomb w N50 jest częściowo artefaktem: Hecatomb odcina kontigi poniżej 1 000 bp (`CONTIG_MINLENGTH`), więc progi QUAST trzeba czytać z tą świadomością.

## 5. Przygotowanie maszyny

Pełny przebieg poszedł na stacji roboczej (Ryzen 7 9850X3D, 8 rdzeni / 16 wątków, 128 GB RAM) w WSL2. Domyślnie WSL widział 61 GB RAM i 16 wątków.

**Dlaczego zmieniliśmy przydział:** pilot pokazał szczyt 43,9 GB, więc pełny przebieg mógł się nie zmieścić, a jednocześnie komputer miał dalej służyć do innej pracy. Ustawiliśmy `.wslconfig` na `memory=80GB`, `swap=16GB`, `processors=12` — 12 wątków dla obliczeń, 4 zostają dla Windows. Po `wsl --shutdown` WSL widział 78 GB. Cofnięcie to skasowanie tego pliku.

W praktyce szczyt pełnego przebiegu wyniósł 68 GiB, więc zapas okazał się potrzebny, a swap nie był użyty ani razu.

## 6. Co-assembly 18 próbek (Hecatomb 1.0.1)

```
hecatomb run --reads samples.tsv --configfile hecatomb.config.yaml \
             --threads 12 --results hecatomb_out --host human
```

`samples.tsv` ma trzy kolumny: nazwa próbki = akcesja SRR, bezwzględne ścieżki R1 i R2.

**Dlaczego trzy kolumny, a nie przełącznik trybu:** w Hecatomb 1.0.1 nie ma flagi `--preprocess paired` (to nowsza wersja); trzykolumnowy TSV sam włącza tryb paired-end. Próba użycia nieistniejącej flagi była jedną z rzeczy, które sprawdziliśmy w kodzie, zamiast zgadywać.

**Dlaczego wszystkie parametry analityczne domyślne:** celem było odtworzenie publikacji, a nie optymalizacja. Zmieniliśmy wyłącznie limity zasobów (12 wątków, 72 000 MB). Każda inna zmiana zniszczyłaby porównywalność.

**Przebieg:** start 28.12 o 15:08, koniec 29.12 o 16:23, czyli **25 h 15 min 31 s**, 190 ze 190 reguł, kod wyjścia 0, szczyt 68,0 GiB, średnio 1115% CPU. Żadna reguła nie padła, nic nie wymagało powtórzenia.

**Gdzie poszedł czas:** fastp to 83 239 s czasu reguł (średnio 1 h 17 min na próbkę) — ponad 90% całości. Wszystkie 18 złożeń MEGAHIT zajęło razem 58 minut, a wspólne złożenie Flye 18 minut przy szczycie 15,2 GB. Czyli wąskim gardłem jest filtracja jakościowa z listą 3 138 sekwencji adapterów i zanieczyszczeń wektorowych oraz deduplikacją, a nie samo składanie.

**Wynik:** 21 755 kontigów, 51 996 593 bp, N50 3 007 bp, najdłuższy 54 957 bp, GC 42,10%.

## 7. Dlaczego wspólne złożenie, a nie 18 osobnych

Porównanie z pilotem na jednej próbce: 6,3× więcej sekwencji, 5,3× więcej kontigów, N50 wyższe o 37% i 3,6× dłuższy najdłuższy kontig. Pulowanie pozwala złożyć genomy fagów, których pokrycie w pojedynczej próbce jest za niskie — i o to chodzi w metodyce Phables, która potem rozplątuje warianty w grafie.

## 8. Wpływ głębokości sekwencjonowania

Z tej samej biblioteki wylosowaliśmy podzbiory: `seqkit sample -p 0.50 -s 42` i `-p 0.25 -s 42`, osobno dla R1 i R2.

**Dlaczego to samo ziarno dla R1 i R2:** inaczej pary się rozjeżdżają i assembler dostaje śmieci. Sprawdziliśmy to wprost — sumy md5 posortowanych list identyfikatorów odczytów R1 i R2 były identyczne we wszystkich trzech frakcjach.

**Dlaczego identyczne parametry:** komendę odczytaliśmy z `spades.log` istniejącego przebiegu 100% (`spades.py --meta -t 8 -m 48`, k = 21,33,55) i użyliśmy dokładnie jej dla podzbiorów, zamiast uruchamiać je „na tym, co akurat jest". Dzięki temu pełnego przebiegu nie trzeba było powtarzać.

**Wynik:** 24,2 / 15,0 / 9,2 Mb przy 100 / 50 / 25%, ale N50 tylko 999 / 957 / 918 bp. Głębokość kupuje więc więcej rzadkich fragmentów (kontigów ≥5 kb jest 276 wobec 66), a nie dłuższe kontigi. Wniosek praktyczny: ciągłości nie da się tu nadrobić sekwencjonowaniem głębiej, tylko pulowaniem próbek.

Zużycie zasobów skaluje się mocno nieliniowo: 1:03:35 / 31,9 GiB, 0:23:40 / 11,9 GiB, 0:05:40 / 2,4 GiB.

## 9. Sprawdzenie, czy wyszło jak u autorów

Pobraliśmy archiwum autorów z Zenodo (10.5281/zenodo.8137197, `Wastewater.zip`) i policzyliśmy metryki **na ich plikach**, zamiast przepisywać liczby z publikacji.

**Najmocniejszy dowód:** najdłuższy kontig jest bit w bit ten sam — 54 957 bp, md5 sekwencji `1a339cef085ab65670d9337a75804406`, ta sama orientacja. Całość: 22 035 vs 21 755 kontigów, 52,43 vs 52,00 Mb, N50 2 975 vs 3 007, GC 42,13 vs 42,10%.

**Dlaczego nie jest identycznie:** Flye nie rozwiązuje powtórzeń w pełni deterministycznie. Nasz graf zachował o 30% więcej połączeń (727 wobec 559), czyli mniej agresywnie scalił powtórzenia, co tłumaczy nieco wyższe N50 i przestawienia w czołówce najdłuższych kontigów. Czasów ani pamięci nie da się porównać, bo autorzy ich nie podają.

## 10. Przekazanie dalej

- **Quality Check** dostaje FASTA i GFA co-assembly (Google Drive, katalog `assembly/`). Złożenia pilotażowe są opisane metrykami w `01_tabele/` i raportami w `04_quast/`.
- **Data Analysis** dostaje graf oraz **oba** zestawy odczytów: surowe z ENA (tak robią autorzy) i te po preprocessingu Hecatomb z `PROCESSING/TMP/p04/` (Google Drive).

Gdzie co leży i jak to zweryfikować: `00_dokumenty/05_PRZEKAZANIE.md` i `06_dane/README.md`.

**Dlaczego akurat p04:** to wyjście reguły `nonhost_read_combine`, czyli po fastp, po usunięciu odczytów ludzkich i po naprawie par, ale **przed normalizacją k-merów**. Odczyty znormalizowane (`ASSEMBLY/*.norm.fastq`) mają spłaszczone liczebności i do analizy pokrycia się nie nadają — to pułapka, w którą łatwo wpaść, bo właśnie one trafiły do MEGAHIT. Etapów wcześniejszych (p01–p03) snakemake już posprzątał.

**Czego nie wolno przeoczyć:** udział odczytów ludzkich jest skrajnie nierówny. SRR6872433 stracił 74% par (zostało 148 529), SRR6872435 36%, SRR6872420 32%, a dwanaście próbek poniżej 1%. Bez tej tabeli normalizacja pokrycia per próbka pokaże te trzy próbki jako sztucznie puste. Z 16 849 221 par fastp zostawił 15 519 456 (92,1%), a po usunięciu odczytów gospodarza zostało 14 460 030 (85,8%).

## 11. Czego świadomie nie zrobiliśmy

- **metaSPAdes na pełnym zestawie 18 próbek** — publikacja używa metaSPAdes tylko dla danych symulowanych (simPhage), a dla danych rzeczywistych Hecatomb. Robienie tego byłoby odejściem od metodyki.
- **Dalsze etapy (Phables, PHAMB, CheckV, VAMB, Gurobi)** — to zakres zespołu Data Analysis. Pliki referencyjne autorów do porównania są w tym samym archiwum z Zenodo (`phables/`, `phamb/`).
- **Strojenia parametrów Hecatomb** — z tego samego powodu co wyżej.

## 12. Co zostało zapisane, żeby dało się to powtórzyć

W repozytorium: `samples.tsv`, configi Hecatomb (nasz i domyślny 1.0.1 do porównania), skrypty pobierania i uruchomienia, komendy pilota, raporty QUAST oraz wersje wszystkich narzędzi łącznie z wersjami pinowanymi wewnątrz środowisk reguł Hecatomb (fastp 0.23.2, MEGAHIT 1.2.9, Flye 2.7.1-b1590, minimap2 2.31, BBMap 38.90, samtools 1.25). Pełne logi snakemake, katalog `BENCHMARKS/` z czasem i pamięcią każdej reguły, pomiary `/usr/bin/time -v` i obrazy grafów z Bandage 0.9.0 zachowano w katalogach roboczych przebiegów; kluczowe liczby z nich są w raportach w `00_dokumenty/`.
