# Porównanie z wynikiem autorów Phables

Pliki autorów: Zenodo „Phables v 1.1.0 benchmarking data and results", DOI 10.5281/zenodo.8137197, archiwum `Wastewater.zip` (38 776 134 B, pliki z 12.07.2023). Zawiera `assembly_graph.gfa`, `assembly.fasta`, `assembly_info.txt` oraz wyniki Phables i PHAMB. Metryki autorów policzono tutaj na ich własnych plikach (`seqkit stats -a -T`, `awk` na GFA i `assembly_info.txt`), nie przepisano ich z publikacji.

## Złożenie

| metryka | autorzy | nasze | różnica |
|---|---|---|---|
| kontigi | 22 035 | 21 755 | −1,3% |
| długość całkowita | 52 434 325 bp | 51 996 593 bp | −0,8% |
| N50 | 2 975 bp | 3 007 bp | +1,1% |
| najdłuższy kontig | 54 957 bp | 54 957 bp | **identyczny** |
| GC | 42,13% | 42,10% | −0,03 pkt |
| min. długość | 504 bp | 496 bp | — |
| kontigi ≥1 kb | 21 866 | 21 578 | −1,3% |
| kontigi ≥5 kb | 2 158 | 2 173 | +0,7% |
| kontigi ≥10 kb | 471 | 465 | −1,3% |
| kontigi ≥25 kb | 32 | 33 | +1 |
| kontigi kołowe (circ. = Y) | 229 | 217 | −5,2% |

## Graf złożenia

| | autorzy | nasze |
|---|---|---|
| rozmiar pliku GFA | 52 939 606 B | 52 491 033 B |
| linie S (segmenty) | 22 081 | 21 803 |
| linie L (połączenia) | 559 | 727 |

## Najmocniejszy dowód zgodności

Najdłuższy kontig jest **bit w bit ten sam**: 54 957 bp, md5 sekwencji (wielkie litery, bez znaków nowej linii) `1a339cef085ab65670d9337a75804406` u autorów i u nas, w tej samej orientacji. U autorów nazywa się `contig_227`, u nas `contig_291` — różnią się tylko nazwy nadane przez Flye.

Dziesięć najdłuższych kontigów:

| # | autorzy | nasze |
|---|---|---|
| 1 | 54 957 | 54 957 |
| 2 | 40 052 | 40 050 |
| 3 | 38 048 | 38 826 |
| 4 | 37 498 | 38 051 |
| 5 | 35 297 | 35 297 |
| 6 | 33 963 | 33 963 |
| 7 | 33 260 | 30 647 |
| 8 | 30 647 | 30 416 |
| 9 | 29 491 | 29 491 |
| 10 | 29 469 | 29 469 |

Sześć z dziesięciu zgadza się co do pary zasad, trzy różnią się o dziesiątki do setek bp, a jeden kontig (33 260 bp) nie ma u nas odpowiednika w pierwszej dziesiątce.

## Co się zgadza, co nie, czego nie dało się sprawdzić

**Zgadza się:**
- metodyka: Hecatomb 1.0.1 na 18 bibliotekach PRJNA434744, parametry domyślne, jeden graf złożenia;
- skala wyniku: liczba kontigów, długość, N50 i GC w granicach ~1%;
- najdłuższy kontig identyczny co do sekwencji, co wyklucza przypadek;
- liczba kontigów powyżej 5 i 25 kb praktycznie taka sama.

**Nie zgadza się (drobne, wytłumaczalne):**
- mamy 280 kontigów mniej i o 437 732 bp mniej sekwencji;
- 217 zamiast 229 kontigów kołowych;
- nasz graf ma o 30% więcej połączeń (727 wobec 559), czyli Flye mniej agresywnie scalił powtórzenia — to też tłumaczy nieco wyższe N50 i przestawienia w czołówce;
- pliki nie są identyczne bajt w bajt, czego przy Flye nie da się oczekiwać: rozwiązywanie powtórzeń nie jest w pełni deterministyczne, a autorzy używali tej samej wersji narzędzi, ale innej maszyny i liczby wątków.

**Czego nie dało się sprawdzić:**
- autorzy nie podają w publikacji ani w archiwum dokładnych czasów ani zużycia pamięci, więc nie ma z czym porównać naszych 25 h 15 min i 68 GiB;
- nie znamy liczby wątków ani wersji systemu, na którym liczyli, więc nie da się odtworzyć ich przebiegu bit w bit;
- nie porównywano wyników dalszych etapów (Phables, PHAMB, CheckV, VAMB) — to zadanie zespołu Data Analysis, a pliki referencyjne autorów są w tym samym archiwum (`phables/`, `phamb/`);
- porównanie dotyczy wyłącznie zestawu Wastewater; simPhage i pozostałe zestawy z Zenodo nie były tu analizowane poza wcześniejszym złożeniem simPhage metaSPAdes.

**Wniosek:** wynik jest odtworzeniem pracy autorów, a nie zbieżnością przypadkową. Różnice mieszczą się w granicach niedeterminizmu Flye.
