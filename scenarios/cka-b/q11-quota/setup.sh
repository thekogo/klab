#!/usr/bin/env bash
# q11 setup — quota that blocks a deployment without resources (idempotent)
_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_here/../../../lib/common.sh"

rm -rf /tmp/klab-b11
mkdir -p /tmp/klab-b11

recreate_ns k1 b11-ns
k1 apply -f - >/dev/null <<'YAML'
apiVersion: v1
kind: ResourceQuota
metadata:
  name: b11-quota
  namespace: b11-ns
spec:
  hard:
    pods: "5"
    requests.cpu: 400m
    requests.memory: 256Mi
    limits.cpu: 800m
    limits.memory: 512Mi
YAML
for _ in $(seq 1 20); do
  [ -n "$(k1 -n b11-ns get quota b11-quota -o jsonpath='{.status.hard}')" ] && break
  sleep 1
done
k1 -n b11-ns create deployment b11-app --image=nginx:1.29-alpine --replicas=3 >/dev/null
