#!/usr/bin/env bash
# q03 setup — reset namespace (idempotent)
_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_here/../../../lib/common.sh"

k1 delete ns q03-ns --ignore-not-found --wait=false >/dev/null 2>&1
k1 delete sc q03-local --ignore-not-found >/dev/null 2>&1
for _ in $(seq 1 60); do k1 create ns q03-ns >/dev/null 2>&1 && break; sleep 1; done
k1 create ns q03-ns >/dev/null 2>&1 || true
