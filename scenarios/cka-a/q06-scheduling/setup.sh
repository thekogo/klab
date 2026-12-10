#!/usr/bin/env bash
# q06 setup — namespace + q06 taint on cluster1-worker (idempotent)
_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_here/../../../lib/common.sh"

k1 delete ns q06-ns --ignore-not-found --wait=false >/dev/null 2>&1
for _ in $(seq 1 60); do
  k1 get ns q06-ns >/dev/null 2>&1 || break
  sleep 2
done

# remove any previous q06 taint first, then apply the exact taint
k1 taint node cluster1-worker q06-role- >/dev/null 2>&1 || true
k1 taint node cluster1-worker q06-role=worker:NoSchedule >/dev/null

k1 create ns q06-ns >/dev/null
