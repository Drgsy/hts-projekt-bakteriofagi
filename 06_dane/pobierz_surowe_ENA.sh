#!/usr/bin/env bash
# Pobiera surowe odczyty PRJNA434744 (18 przebiegów, 36 plików FASTQ.gz, ok. 7 GB) z ENA
# i sprawdza sumy md5 podane przez ENA (md5_raw_ena.txt, z ENA Portal API, filereport).
#
# Użycie:  bash pobierz_surowe_ENA.sh [katalog_docelowy]     (domyślnie ./reads_raw)
# Wymaga:  curl, md5sum (coreutils)
#
# Pliki ENA nazywają się <SRR>_1/_2.fastq.gz. Na końcu skrypt tworzy dowiązania
# <SRR>_R1/_R2.fastq.gz, czyli nazwy użyte w samples.tsv dla Hecatomb.
# Uwaga: w naszym przebiegu odczyty pobrano z lustra NCBI SRA (fasterq-dump), więc
# NASZE pliki .fastq.gz mają inne md5 niż pliki ENA (co najmniej inna kompresja),
# ale te same odczyty: liczby odczytów zgadzają się z read_count ENA dla wszystkich 18 przebiegów.
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUT="${1:-reads_raw}"
TSV="$HERE/ena_fastq_md5.tsv"
MD5="$HERE/md5_raw_ena.txt"
mkdir -p "$OUT"
cd "$OUT"

tail -n +2 "$TSV" | cut -f4 | tr ';' '\n' | while read -r path; do
  f="$(basename "$path")"
  if [ -s "$f" ] && grep " $f\$" "$MD5" | md5sum -c --quiet - 2>/dev/null; then
    echo "OK (już jest) $f"; continue
  fi
  echo "pobieram $f"
  curl -fSL --retry 5 --retry-delay 10 -C - -o "$f" "https://$path"
done

echo "== weryfikacja md5 =="
md5sum -c "$MD5"

for f in SRR*_1.fastq.gz; do
  s="${f%_1.fastq.gz}"
  ln -sf "${s}_1.fastq.gz" "${s}_R1.fastq.gz"
  ln -sf "${s}_2.fastq.gz" "${s}_R2.fastq.gz"
done
echo "Gotowe: $(ls SRR*_1.fastq.gz | wc -l) przebiegów w $(pwd)"
