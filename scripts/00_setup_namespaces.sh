#!/bin/bash
# Run as root on Ubuntu with OpenSSL 3.5 and curl. Creates the emulated link.
ip netns add srv; ip netns add cli
ip link add veth-s type veth peer name veth-c
ip link set veth-s netns srv; ip link set veth-c netns cli
ip -n srv addr add 10.0.0.1/24 dev veth-s
ip -n cli addr add 10.0.0.2/24 dev veth-c
ip -n srv link set veth-s up; ip -n cli link set veth-c up
ip netns exec srv ethtool -K veth-s tso off gso off gro off
ip netns exec cli ethtool -K veth-c tso off gso off gro off
# Self-signed ECDSA P-256 certificate and server (keep running in background)
openssl req -x509 -newkey ec -pkeyopt ec_paramgen_curve:prime256v1 -nodes \
  -keyout key.pem -out cert.pem -subj "/CN=srv" -days 30
ip netns exec srv openssl s_server -accept 4433 -cert cert.pem -key key.pem -tls1_3 -www -quiet >/dev/null 2>&1 &
