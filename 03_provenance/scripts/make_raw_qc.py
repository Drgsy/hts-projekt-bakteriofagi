#!/usr/bin/env python3
"""Summarise FastQC/MultiQC output into raw_qc.tsv (one row per FASTQ file)."""
import csv, ast, collections
D = '/work/qc/multiqc/multiqc_data/'

def plot(fn):
    out = {}
    for r in csv.reader(open(D + fn), delimiter='\t'):
        if r[0] == 'Sample':
            continue
        out[r[0]] = [ast.literal_eval(x) for x in r[1:] if x]
    return out

fq = {r['Sample']: r for r in csv.DictReader(open(D + 'multiqc_fastqc.txt'), delimiter='\t')}
qual = plot('fastqc_per_base_sequence_quality_plot.txt')
adapt = plot('fastqc_adapter_content_plot.txt')
over = {r['Sample']: r for r in csv.DictReader(open(D + 'fastqc_overrepresented_sequences_plot.txt'), delimiter='\t')}
maxad = collections.defaultdict(lambda: (0.0, ''))
for k, v in adapt.items():
    s, name = k.split(' - ', 1)
    m = max(y for _, y in v)
    if m >= maxad[s][0]:
        maxad[s] = (m, name)
mods = ['per_base_sequence_quality', 'per_sequence_quality_scores', 'per_base_sequence_content',
        'per_sequence_gc_content', 'per_base_n_content', 'sequence_length_distribution',
        'sequence_duplication_levels', 'overrepresented_sequences', 'adapter_content']
rows = []
for s in sorted(fq):
    q = [y for _, y in qual[s]]
    o = over.get(s, {})
    rows.append(dict(
        file=fq[s]['Filename'], run=s.rsplit('_', 1)[0], mate=s.rsplit('_', 1)[1],
        reads=int(float(fq[s]['Total Sequences'])), total_bases=fq[s]['Total Bases'],
        length_range=fq[s]['Sequence length'], mean_length=round(float(fq[s]['avg_sequence_length']), 1),
        gc_pct=fq[s]['%GC'], dedup_pct=round(float(fq[s]['total_deduplicated_percentage']), 1),
        mean_Q_first_pos=round(q[0], 1), min_mean_Q_any_pos=round(min(q), 1), mean_Q_last_pos=round(q[-1], 1),
        max_adapter_pct=round(maxad[s][0], 2), max_adapter_type=maxad[s][1],
        overrep_top_pct=round(float(o.get('Top overrepresented sequence', 0) or 0), 3),
        overrep_other_pct=round(float(o.get('Sum of remaining overrepresented sequences', 0) or 0), 3),
        **{m: fq[s][m] for m in mods}))
with open('/work/qc/raw_qc.tsv', 'w', newline='') as f:
    w = csv.DictWriter(f, fieldnames=list(rows[0]), delimiter='\t'); w.writeheader(); w.writerows(rows)
print(len(rows), 'files')
for m in mods:
    c = collections.Counter(r[m] for r in rows); print(m, dict(c))
for k in ['reads', 'mean_length', 'gc_pct', 'dedup_pct', 'min_mean_Q_any_pos', 'mean_Q_last_pos', 'max_adapter_pct']:
    v = [float(r[k]) for r in rows]; print(k, 'min', min(v), 'max', max(v))
