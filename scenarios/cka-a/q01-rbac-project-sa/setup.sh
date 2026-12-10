#!/usr/bin/env bash
# q01 setup — create the namespace, clean previous state (idempotent)
_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_here/../../../lib/common.sh"

k1 delete ns project-jupiter --ignore-not-found --wait=false >/dev/null 2>&1
k1 delete clusterrole.rbac.authorization.k8s.io/jupiter-pv-cr --ignore-not-found >/dev/null 2>&1
k1 delete clusterrolebinding.rbac.authorization.k8s.io/jupiter-pv-crb --ignore-not-found >/dev/null 2>&1
sleep 2
k1 create ns project-jupiter >/dev/null
