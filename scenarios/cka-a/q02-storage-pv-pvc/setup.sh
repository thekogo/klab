#!/usr/bin/env bash
# q02 setup — reset namespace, PV and the node data directory (idempotent)
_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_here/../../../lib/common.sh"

k1 delete ns q02-ns --ignore-not-found --wait=false >/dev/null 2>&1
k1 delete pv q02-pv --ignore-not-found --wait=false >/dev/null 2>&1
# wait for the namespace to actually go away, then recreate it
for _ in $(seq 1 60); do k1 create ns q02-ns >/dev/null 2>&1 && break; sleep 1; done
k1 create ns q02-ns >/dev/null 2>&1 || true
# wait for any old q02-pv to finish terminating
for _ in $(seq 1 60); do k1 get pv q02-pv >/dev/null 2>&1 || break; sleep 1; done

ksshx cluster1-worker rm -rf /tmp/q02-data
ksshx cluster1-worker mkdir -p /tmp/q02-data
ksshx cluster1-worker bash -c 'echo q02-storage-ok > /tmp/q02-data/index.html'
