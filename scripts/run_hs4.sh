#!/bin/bash
# Paired alternating design for RTT 100 and 200 ms at 0% loss.
cd /home/ubuntu/results
N=200; WARM=6
OUT=hs4.csv
echo "rtt_ms,group,pair,warm,time_connect,time_appconnect,rc" > $OUT
for rtt in 100 200; do
  d=$((rtt/2))
  ip netns exec srv tc qdisc replace dev veth-s root netem delay ${d}ms loss 0%
  ip netns exec cli tc qdisc replace dev veth-c root netem delay ${d}ms loss 0%
  sleep 3
  for i in $(seq $((WARM+N))); do
    if [ $((i%2)) -eq 0 ]; then order="X25519 X25519MLKEM768"; else order="X25519MLKEM768 X25519"; fi
    w=0; [ $i -le $WARM ] && w=1
    for g in $order; do
      out=$(timeout 30 ip netns exec cli curl -sk --tlsv1.3 --curves $g -o /dev/null \
        -w '%{time_connect} %{time_appconnect}' https://10.0.0.1:4433/ </dev/null)
      rc=$?; read tc ta <<< "$out"
      echo "$rtt,$g,$i,$w,$tc,$ta,$rc" >> $OUT
    done
  done
done
echo DONE
