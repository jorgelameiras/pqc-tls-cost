# Blocked design: medians, IQR, p95 and bootstrap CI of the difference of medians.
import csv, random, statistics as s, collections
random.seed(1)
d = collections.defaultdict(list)
for r in csv.DictReader(open('hs3.csv')):
    if r['rc'] == '0' and r['warm'] == '0':
        d[(r['group'], int(r['rtt_ms']), int(r['loss_pct']))].append(
            (float(r['time_appconnect']) - float(r['time_connect'])) * 1000)
for k in sorted(d):
    v = sorted(d[k]); q = s.quantiles(v, n=4)
    print(k, 'n=%d' % len(v), 'median=%.2f' % s.median(v),
          'IQR=%.2f-%.2f' % (q[0], q[2]), 'p95=%.1f' % v[int(.95*(len(v)-1))])
def boot(a, b, n=2000):
    out = []
    for _ in range(n):
        ra = [random.choice(a) for _ in a]; rb = [random.choice(b) for _ in b]
        out.append(s.median(rb) - s.median(ra))
    out.sort(); return out[int(.025*n)], out[int(.975*n)]
for rtt in (0, 20, 100, 200):
    for loss in (0, 1, 3):
        a = d[('X25519', rtt, loss)]; b = d[('X25519MLKEM768', rtt, loss)]
        lo, hi = boot(a, b)
        print(rtt, loss, 'diff=%.2f' % (s.median(b) - s.median(a)), '95%% CI [%.2f, %.2f]' % (lo, hi))
