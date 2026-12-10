#!/usr/bin/env bash
# q07 setup — namespace + deployment WITHOUT resource requests (idempotent)
_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_here/../../../lib/common.sh"

k1 delete ns q07-ns --ignore-not-found --wait=false >/dev/null 2>&1
for _ in $(seq 1 60); do
  k1 get ns q07-ns >/dev/null 2>&1 || break
  sleep 2
done

k1 create ns q07-ns >/dev/null
k1 -n q07-ns create deployment q07-deploy \
  --image=nginx:1.29-alpine --replicas=2 >/dev/null
# tolerate the q06 taint (setup order: q06 taints the only schedulable worker)
k1 -n q07-ns patch deployment q07-deploy --type=strategic \
  -p '{"spec":{"template":{"spec":{"tolerations":[{"key":"q06-role","operator":"Exists","effect":"NoSchedule"}]}}}}' >/dev/null
k1 -n q07-ns rollout status deployment/q07-deploy --timeout=180s >/dev/null
