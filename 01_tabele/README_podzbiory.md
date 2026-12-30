# Podzbiory głębokości — SRR6872432 (metaSPAdes 3.15.5)

Podzbiory losowano z surowych, nieprzyciętych odczytów: `seqkit sample -p 0.50 -s 42` i `-p 0.25 -s 42`, osobno dla R1 i R2, ziarno 42. Liczby par: 984 248 / 491 937 / 245 906. Synchronizację par potwierdzono sumami md5 posortowanych list identyfikatorów odczytów — R1 i R2 zgodne w każdej frakcji:

```
100pct  9a496949677acd2e216b9082b46eab70
50pct   4bf278475823c6deb38547fdd18e301e
25pct   144261a1bd03d02b0e008620e5992c4e
```

Wszystkie trzy złożenia wykonano tą samą komendą, różniło je wyłącznie wejście:

```
spades.py --meta -1 <R1> -2 <R2> -o <out> -t 8 -m 48      # SPAdes 3.15.5, k = 21,33,55
```

Metryki: `subsampling_metrics.tsv` (QUAST 5.3.0, `--min-contig 500`). Dla porównania dołączono wiersze z Hecatomb 1.0.1: pilot na tej samej próbce i co-assembly 18 próbek.

## Co widać

- Długość złożenia skaluje się prawie liniowo z głębokością: 24,2 / 15,0 / 9,2 Mb (50% daje 62%, a 25% daje 38% długości pełnego przebiegu).
- Ciągłość prawie nie drgnie: N50 spada tylko z 999 do 957 i 918 bp, N90 z 542 do 534 bp. Najdłuższy kontig przy 50% jest nawet nieco dłuższy (18 284 bp) niż przy 100% (17 495 bp) — to szum rozwiązywania grafu, nie realny zysk.
- Rośnie natomiast liczba długich kontigów: ≥5 kb 66 → 145 → 276, ≥10 kb 4 → 8 → 23. Dodatkowa głębokość kupuje więc więcej fragmentów o niskiej liczebności, a nie dłuższe kontigi.
- GC rośnie przy malejącej głębokości (43,44 → 43,98 → 44,51%), co odpowiada wypadaniu nisko pokrytych fragmentów bogatych w AT.
- Płaskie N50 jest zarazem argumentem, dlaczego wspólne złożenie 18 bibliotek (N50 3 007) wygrywa z dowolną głębokością jednej próbki: decyduje pulowanie, nie liczba odczytów.
- Zużycie zasobów skaluje się mocno nieliniowo: 1:03:35 / 31,9 GiB przy 100%, 0:23:40 / 11,9 GiB przy 50%, 0:05:40 / 2,4 GiB przy 25%.

## Uwaga metodyczna
`seqkit stats` bez filtra długości daje inne N50 (598 / 577 / 568 bp), bo liczy też kontigi poniżej 500 bp. Porównania w tabeli są spójnie na progu QUAST `--min-contig 500`. Wiersze Hecatomb mają niższą liczbę kontigów również dlatego, że Hecatomb odcina kontigi poniżej 1 000 bp (`CONTIG_MINLENGTH`), więc nie jest to czysty wynik samego assemblera.

## Pliki wytworzone (katalog roboczy pilota, nie dołączone do repozytorium)
- `reads_subsets/SRR6872432_{50,25}pct_R{1,2}.fastq.gz`
- `metaspades_{100,50,25}pct/` — `contigs.fasta`, `scaffolds.fasta`, grafy, `spades.log`, `command.sh`
- `quast_subsets/` — `report.tsv`, `report.html`, `report.pdf`, `icarus.html`
- `bandage_png/pilot_hecatomb_graph.png` (205 325 B), `bandage_png/full_coassembly_graph.png` (870 113 B) — Bandage 0.9.0, `--height 2000 --colour depth`
- `logs/20_*`, `21_*`, `22_*`, `23_*`, `24_*` oraz skrypty `20_subsets_chain.sh`, `23_bandage.sh`, `24_bandage_img.sh`
