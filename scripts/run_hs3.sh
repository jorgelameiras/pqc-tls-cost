#!/bin/bash
# Blocked design: one block per (group, RTT, loss), random block order.
cd /home/ubuntu/results
N=100; WARM=5; PASSES=1
OUT=hs3.csv
echo "pass,group,rtt_ms,loss_pct,warm,time_connect,time_appconnect,rc" > $OUT
for p in $(seq $PASSES); do
  for g in X25519 X25519MLKEM768; do
    for rtt in 0 20 100 200; do
      for loss in 0 1 3; do echo "$g $rtt $loss"; done
    done
  done | shuf | while read g rtt loss; do
    d=$((rtt/2))
    ip netns exec srv tc qdisc replace dev veth-s root netem delay ${d}ms loss ${loss}%
    ip netns exec cli tc qdisc replace dev veth-c root netem delay ${d}ms loss ${loss}%
    sleep 2
    for i in $(seq $((WARM+N))); do
      w=0; [ $i -le $WARM ] && w=1
      out=$(timeout 30 ip netns exec cli curl -sk --tlsv1.3 --curves $g -o /dev/null \
        -w '%{time_connect} %{time_appconnect}' https://10.0.0.1:4433/ </dev/null)
      rc=$?; read tc ta <<< "$out"
      echo "$p,$g,$rtt,$loss,$w,$tc,$ta,$rc" >> $OUT
    done
  done
done
echo DONE
