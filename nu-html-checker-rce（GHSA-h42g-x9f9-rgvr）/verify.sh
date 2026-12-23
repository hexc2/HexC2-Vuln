#!/usr/bin/env bash
# 漏洞版 / 修复版对照验证：GHSA-h42g-x9f9-rgvr
# 用法：./verify.sh
set -euo pipefail
cd "$(dirname "$0")"
export LAB_FLAG="${LAB_FLAG:-hexc2{verify-local-0000}}"
docker compose up -d --build
trap 'docker compose down -v >/dev/null 2>&1 || true' EXIT

for i in $(seq 1 90); do
  a=$(curl -s -o /dev/null -w '%{http_code}' http://127.0.0.1:28190/ || true)
  b=$(curl -s -o /dev/null -w '%{http_code}' http://127.0.0.1:28191/ || true)
  [ "$a" = "200" ] && [ "$b" = "200" ] && break
  sleep 1
done

echo '=== vulnerable (26.12.17) ==='
python3 exploit/poc.py --target http://127.0.0.1:28190 || true
echo '=== fixed (26.12.22) ==='
set +e
python3 exploit/poc.py --target http://127.0.0.1:28191 2>&1 | tail -2
set -e
