# Cost of post-quantum TLS: measurement harness and data

Course project, CIS6395, University of Central Florida (Fall 2026). Author: Jorge Lameiras.
Report: "Measuring the Cost of Post-Quantum Transport Security: An Experimental Evaluation of Cryptographic Primitives".

This repository holds the scripts, analysis code, and raw data behind the report. It compares the hybrid group X25519MLKEM768 with X25519 in OpenSSL 3.5, and AES-GCM with ChaCha20-Poly1305 with and without AES-NI.

## Environment used
Windows 11 host (i7-10700F, 16 GB), Multipass/VirtualBox VM, Ubuntu 26.04.1, kernel 7.0.0-34-generic, 4 vCPU, 4 GB, OpenSSL 3.5.5, curl 8.18.0.

## Layout
- `scripts/00_setup_namespaces.sh`: network namespaces, veth pair, certificate, server.
- scripts/run_speed.sh: AEAD, KEM and signature speed (`openssl speed`).
- scripts/run_hs3.sh: blocked handshake design (RTT 0/20/100/200 ms, loss 0/1/3%).
- scripts/run_hs4.sh: paired alternating design (RTT 100/200 ms, 0% loss).
- analysis/: medians, bootstrap CIs (2000 resamples, seed 1).
- data/: raw outputs (CSV and text files).

## Reproduce
1. Run sudo scripts/00_setup_namespaces.sh on a Linux machine with OpenSSL 3.5 and curl.
2. Run scripts/run_speed.sh, then sudo scripts/run_hs3.sh, then sudo scripts/run_hs4.sh.
3. Copy the output files next to the analysis scripts and run python3 analysis/analyze_hs3.py and python3 analysis/analyze_hs4.py.

## Limits
One VM on one host; emulated, uncalibrated RTT; curl -k (no certificate verification); ECDSA P-256 certificate (signatures not measured); handshake only. See the report for details.
