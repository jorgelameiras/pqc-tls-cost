#!/bin/bash
# Primitive benchmarks (AEAD with and without AES-NI, KEM, signatures).
cd ~/results
{ uname -a; openssl version -a; lscpu; } > env.txt
openssl speed -elapsed -seconds 3 ecdhx25519 ecdhp256 rsa2048 > pk-classical.txt 2>&1
openssl speed -elapsed -seconds 3 -kem-algorithms > kem.txt 2>&1
openssl speed -elapsed -seconds 3 -signature-algorithms > sig.txt 2>&1
for c in aes-128-gcm aes-256-gcm chacha20-poly1305; do
  for b in 64 1024 16384 65536; do
    echo "== $c $b"; openssl speed -elapsed -seconds 3 -bytes $b -evp $c 2>&1
  done
done > aead.txt
MASK='~0x200000000000000:~0x20000000000:~0x0:~0x0:~0x0'
for c in aes-128-gcm aes-256-gcm chacha20-poly1305; do
  for b in 64 1024 16384 65536; do
    echo "== $c $b"; env OPENSSL_ia32cap="$MASK" openssl speed -elapsed -seconds 3 -bytes $b -evp $c 2>&1
  done
done > aead-noaesni.txt
