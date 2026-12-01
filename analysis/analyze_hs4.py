# Paired design: bootstrap over the within-pair differences.
import csv, random, statistics as s, collections
random.seed(1)
rows = collections.defaultdict(dict)
for r in csv.DictReader(open('hs4.csv')):
    if r['rc'] == '0' and r['warm'] == '0':
        rows[(int(r['rtt_ms']), int(r['pair']))][r['group']] = (float(r['time_appconnect']) - float(r['time_connect'])) * 1000
for rtt in (100, 200):
    p = [v for (k, i), v in rows.items() if k == rtt and len(v) == 2]
    d = [v['X25519MLKEM768'] - v['X25519'] for v in p]
    b = sorted(s.median(random.choices(d, k=len(d))) for _ in range(2000))
    print(rtt, 'pairs=%d' % len(d),
          'X25519=%.2f' % s.median(v['X25519'] for v in p),
          'hybrid=%.2f' % s.median(v['X25519MLKEM768'] for v in p),
          'paired diff=%.2f CI [%.2f, %.2f]' % (s.median(d), b[50], b[1950]))
