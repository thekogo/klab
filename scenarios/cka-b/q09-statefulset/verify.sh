#!/usr/bin/env bash
# q09 verify — checks are numbered after the subtasks in question.md
_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_here/../../../lib/common.sh"

sts() { k1 -n b09-ns get sts b09-db -o json | jq -e "$1"; }

svc_ok() { k1 -n b09-ns get svc b09-db -o json | jq -e '.spec.clusterIP == "None" and .spec.selector == {"app": "b09-db"} and any(.spec.ports[]; .port == 80)'; }
sts_ok() {
  sts '.spec.serviceName == "b09-db" and (.spec.template.spec.containers[0] | .image == "nginx:1.29-alpine"
      and any(.volumeMounts[]; .name == "data" and .mountPath == "/data"))
    and .status.readyReplicas == .spec.replicas and .spec.replicas >= 2'
}
template_ok() {
  sts 'any(.spec.volumeClaimTemplates[]; .metadata.name == "data" and .spec.storageClassName == "standard"
    and .spec.accessModes == ["ReadWriteOnce"] and .spec.resources.requests.storage == "100Mi")'
}
marker_ok() { [ "$(k1 -n b09-ns exec b09-db-1 -- cat /data/marker)" = keep-me ]; }
policy_ok() { sts '.spec.persistentVolumeClaimRetentionPolicy | .whenScaled == "Delete" and .whenDeleted == "Retain"'; }
scaled_ok() {
  local i
  for i in $(seq 1 15); do
    [ "$(k1 -n b09-ns get pvc -o name | sort | xargs)" = "persistentvolumeclaim/data-b09-db-0 persistentvolumeclaim/data-b09-db-1" ] \
      && sts '.spec.replicas == 2 and .status.readyReplicas == 2' && return 0
    sleep 2
  done
  return 1
}

check "1. Headless service b09-db selects app=b09-db" svc_ok
check "2. StatefulSet b09-db is ready and mounts data at /data" sts_ok
check "2. Claim template data: standard, ReadWriteOnce, 100Mi" template_ok
check "3. /data/marker is still present in b09-db-1" marker_ok
check "4. PVCs are deleted on scale-down and kept on deletion" policy_ok
check "4. 2 replicas are left and the PVC of b09-db-2 is gone" scaled_ok
