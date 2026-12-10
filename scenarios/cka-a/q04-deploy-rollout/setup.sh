#!/usr/bin/env bash
# q04 setup — reset namespace and create the initial deployment (idempotent)
_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_here/../../../lib/common.sh"

k1 delete ns q04-ns --ignore-not-found --wait=false >/dev/null 2>&1
for _ in $(seq 1 60); do k1 create ns q04-ns >/dev/null 2>&1 && break; sleep 1; done
k1 create ns q04-ns >/dev/null 2>&1 || true

k1 -n q04-ns create deployment q04-deploy --image=nginx:1.27-alpine --replicas=3 >/dev/null
k1 -n q04-ns annotate deployment q04-deploy kubernetes.io/change-cause='initial deploy' --overwrite >/dev/null
# make sure the first revision's ReplicaSet carries the change-cause for history
rs="$(k1 -n q04-ns get rs -l app=q04-deploy -o jsonpath='{.items[0].metadata.name}')"
k1 -n q04-ns annotate rs "$rs" kubernetes.io/change-cause='initial deploy' --overwrite >/dev/null
