#!/usr/bin/env bash
# q05 setup — reset namespace (idempotent)
_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_here/../../../lib/common.sh"

k1 delete ns q05-ns --ignore-not-found --wait=false >/dev/null 2>&1
for _ in $(seq 1 60); do k1 create ns q05-ns >/dev/null 2>&1 && break; sleep 1; done
k1 create ns q05-ns >/dev/null 2>&1 || true
