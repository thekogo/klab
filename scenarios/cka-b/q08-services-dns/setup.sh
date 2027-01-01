#!/usr/bin/env bash
# q08 setup — deployment without port definition and a client pod (idempotent)
_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_here/../../../lib/common.sh"

rm -rf /tmp/klab-b08
mkdir -p /tmp/klab-b08

recreate_ns k1 b08-ns
k1 -n b08-ns create deployment b08-web --image=nginx:1.29-alpine --replicas=2 >/dev/null
k1 -n b08-ns run b08-client --image=busybox:1.36 --command -- sleep infinity >/dev/null
k1 -n b08-ns wait --for=condition=Ready pod --all --timeout=180s >/dev/null
