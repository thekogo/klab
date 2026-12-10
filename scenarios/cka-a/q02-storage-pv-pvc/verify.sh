#!/usr/bin/env bash
# q02 verify — one check per numbered subtask in question.md
_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_here/../../../lib/common.sh"
NS=q02-ns

# 1. PersistentVolume
check "1. PV q02-pv: capacity 1Gi, RWO, reclaim policy Retain" \
  bash -c 'k1 get pv q02-pv -o json | jq -e '\''.spec.capacity.storage == "1Gi" and (.spec.accessModes | index("ReadWriteOnce")) != null and .spec.persistentVolumeReclaimPolicy == "Retain"'\'''
check "1. PV q02-pv: hostPath /tmp/q02-data" \
  bash -c 'k1 get pv q02-pv -o json | jq -e '\''.spec.hostPath.path == "/tmp/q02-data"'\'''
check "1. Staged index.html intact on cluster1-worker and served from the volume" \
  bash -c 'ksshx cluster1-worker cat /tmp/q02-data/index.html | grep -q q02-storage-ok && k1 -n q02-ns exec q02-pod -- cat /usr/share/nginx/html/index.html | grep -q q02-storage-ok'

# 2. PersistentVolumeClaim
check "2. PVC q02-pvc: 500Mi, RWO, Bound" \
  bash -c 'k1 -n q02-ns get pvc q02-pvc -o json | jq -e '\''.spec.resources.requests.storage == "500Mi" and (.spec.accessModes | index("ReadWriteOnce")) != null and .status.phase == "Bound"'\'''
check "2. PVC q02-pvc bound to PV q02-pv" \
  bash -c 'k1 get pv q02-pv -o json | jq -e '\''.spec.claimRef.name == "q02-pvc" and .spec.claimRef.namespace == "q02-ns"'\'''

# 3. Pod
check "3. Pod q02-pod Running, nginx:1.29-alpine, on cluster1-worker" \
  bash -c 'k1 -n q02-ns get pod q02-pod -o json | jq -e '\''.status.phase == "Running" and .spec.containers[0].image == "nginx:1.29-alpine" and .spec.nodeName == "cluster1-worker"'\'''
check "3. Pod q02-pod mounts PVC q02-pvc at /usr/share/nginx/html" \
  bash -c 'k1 -n q02-ns get pod q02-pod -o json | jq -e '\''.spec.containers[0].volumeMounts as $m | .spec.volumes as $vs | [$m[] | select(.mountPath == "/usr/share/nginx/html") | .name as $v | $vs[] | select(.name == $v) | .persistentVolumeClaim.claimName] | index("q02-pvc") != null'\'''
check "3. Pod q02-pod serves the staged index.html" \
  bash -c 'k1 -n q02-ns exec q02-pod -- wget -qO- http://localhost | grep -q q02-storage-ok'
