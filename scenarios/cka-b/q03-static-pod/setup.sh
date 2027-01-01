#!/usr/bin/env bash
# q03 setup — rogue static pod on worker2, nothing on worker1 (idempotent)
_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_here/../../../lib/common.sh"

M=/etc/kubernetes/manifests

# remove answers and the rogue pod from earlier runs on both nodes: any manifest in b03-ns
for n in cluster1-worker1 cluster1-worker2; do
  ksshx "$n" sh -c "mkdir -p $M; grep -lsE 'b03-(static|legacy|ns)' $M/* | xargs -r rm -f"
done
for _ in $(seq 1 60); do
  [ -z "$(k1 -n b03-ns get pods -o name 2>/dev/null | grep -E 'b03-(static|legacy)')" ] && break
  sleep 2
done

recreate_ns k1 b03-ns

docker exec -i "$(node_container cluster1-worker2)" sh -c "cat > $M/node-agent.yaml" <<'YAML'
apiVersion: v1
kind: Pod
metadata:
  name: b03-legacy
  namespace: b03-ns
  labels:
    app: b03-legacy
spec:
  terminationGracePeriodSeconds: 1
  containers:
  - name: agent
    image: busybox:1.36
    command: ["sleep", "infinity"]
YAML

for _ in $(seq 1 60); do
  k1 -n b03-ns get pods -o name 2>/dev/null | grep -q b03-legacy && break
  sleep 2
done
