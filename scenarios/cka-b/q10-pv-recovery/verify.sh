#!/usr/bin/env bash
# q10 verify — checks are numbered after the subtasks in question.md
_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_here/../../../lib/common.sh"

pv_bound() {
  k1 get pv b10-pv -o json | jq -e '.status.phase == "Bound" and .spec.claimRef.namespace == "b10-ns" and .spec.claimRef.name == "b10-data"
    and .spec.persistentVolumeReclaimPolicy == "Retain" and .spec.hostPath.path == "/var/lib/klab-b10"'
}
pvc_ok() {
  k1 -n b10-ns get pvc b10-data -o json | jq -e '.status.phase == "Bound" and .spec.volumeName == "b10-pv"
    and .spec.accessModes == ["ReadWriteOnce"] and .spec.resources.requests.storage == "200Mi"'
}
app_ok() {
  k1 -n b10-ns get deploy b10-orders -o json | jq -e 'any(.spec.template.spec.volumes[]; .name == "data" and .persistentVolumeClaim.claimName == "b10-data")' \
    && k1 -n b10-ns rollout status deploy/b10-orders --timeout=30s
}
data_ok() { k1 -n b10-ns exec deploy/b10-orders -- cat /data/orders.txt | grep -qx 'order-1002 shipped'; }
scratch_ok() {
  local pv; pv="$(k1 -n b10-ns get pvc b10-scratch -o jsonpath='{.spec.volumeName}')"
  [ -n "$pv" ] && k1 get pv "$pv" -o json | jq -e '.spec.persistentVolumeReclaimPolicy == "Retain" and .status.phase == "Bound"'
}

check "1. PersistentVolume b10-pv is in use again" pv_bound
check "2. PVC b10-data (200Mi, ReadWriteOnce) is bound to b10-pv" pvc_ok
check "3. Deployment b10-orders runs with PVC b10-data" app_ok
check "3. The old data is visible in /data/orders.txt" data_ok
check "4. The volume behind b10-scratch is retained" scratch_ok
