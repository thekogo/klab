#!/usr/bin/env bash
# q16 setup — create namespace, clean previous state (idempotent)
_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_here/../../../lib/common.sh"

# CRD is cluster-scoped: delete it explicitly, deleting the ns would not
k1 delete crd widgets.q16.example.com --ignore-not-found >/dev/null 2>&1
k1 delete ns q16-ns --ignore-not-found --wait=false >/dev/null 2>&1
# wait for the namespace to fully terminate (can be slow with workloads inside)
for _ in $(seq 1 60); do
  k1 get ns q16-ns >/dev/null 2>&1 || break
  sleep 1
done
k1 create ns q16-ns >/dev/null 2>&1 || { sleep 5; k1 create ns q16-ns >/dev/null; }
