#!/usr/bin/env python3
"""Build run_manifest.tsv and Hecatomb samples.tsv from ENA filereport + seqkit stats; verify pair counts."""
import csv, sys
ena = {r['run_accession']: r for r in csv.DictReader(open('/work/raw/ena_filereport.tsv'), delimiter='\t')}
stats = {r['file'].split('/')[-1]: r for r in csv.DictReader(open('/work/qc/seqkit_raw_stats.tsv'), delimiter='\t')}
rows = []
ok = True
for srr in sorted(ena):
    e = ena[srr]
    r1, r2 = f'/work/raw/{srr}_R1.fastq.gz', f'/work/raw/{srr}_R2.fastq.gz'
    n1 = int(stats[f'{srr}_R1.fastq.gz']['num_seqs']); n2 = int(stats[f'{srr}_R2.fastq.gz']['num_seqs'])
    match = (n1 == n2 == int(e['read_count']))
    ok &= match
    rows.append(dict(SRR=srr, sample_alias=e['sample_alias'], BioSample=e['sample_accession'],
                     platform='ILLUMINA', instrument=e['instrument_model'], library_layout=e['library_layout'],
                     library_strategy=e['library_strategy'], R1=r1, R2=r2, R1_reads=n1, R2_reads=n2,
                     ENA_read_count=e['read_count'], pairs_match=match,
                     R1_avg_len=stats[f'{srr}_R1.fastq.gz']['avg_len'], R2_avg_len=stats[f'{srr}_R2.fastq.gz']['avg_len']))
with open('/work/manifest/run_manifest.tsv', 'w', newline='') as f:
    w = csv.DictWriter(f, fieldnames=list(rows[0]), delimiter='\t'); w.writeheader(); w.writerows(rows)
with open('/work/manifest/samples.tsv', 'w') as f:
    for r in rows:
        f.write(f"{r['SRR']}\t{r['R1']}\t{r['R2']}\n")
print('all pairs match ENA:', ok, 'n runs:', len(rows), 'total pairs:', sum(r['R1_reads'] for r in rows))
sys.exit(0 if ok else 1)
