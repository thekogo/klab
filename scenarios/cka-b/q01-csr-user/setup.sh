#!/usr/bin/env bash
# q01 setup — namespace with a pod, clean previous user (idempotent)
_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_here/../../../lib/common.sh"

k1 delete csr b01-dana --ignore-not-found >/dev/null 2>&1
rm -rf /tmp/klab-b01
mkdir -p /tmp/klab-b01

recreate_ns k1 b01-ns
k1 -n b01-ns run b01-web --image=nginx:1.29-alpine >/dev/null
