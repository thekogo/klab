#!/usr/bin/env bash
# q03 verify — one check per numbered subtask in question.md
_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_here/../../../lib/common.sh"
NS=q03-ns

# 1. StorageClass
check "1. StorageClass q03-local: provisioner rancher.io/local-path, Retain, WaitForFirstConsumer" \
  bash -c 'k1 get sc q03-local -o json | jq -e '\''.provisioner == "rancher.io/local-path" and .reclaimPolicy == "Retain" and .volumeBindingMode == "WaitForFirstConsumer"'\'''
check "1. StorageClass q03-local is NOT the default class" \
  bash -c 'k1 get sc q03-local -o json | jq -e '\''.metadata.annotations["storageclass.kubernetes.io/is-default-class"] != "true"'\'''

# 2. PersistentVolumeClaim
check "2. PVC q03-pvc: 100Mi, RWO, storageClass q03-local, Bound" \
  bash -c 'k1 -n q03-ns get pvc q03-pvc -o json | jq -e '\''.spec.resources.requests.storage == "100Mi" and (.spec.accessModes | index("ReadWriteOnce")) != null and .spec.storageClassName == "q03-local" and .status.phase == "Bound"'\'''
check "2. Provisioned PV is bound to q03-pvc" \
  bash -c 'v="$(k1 -n q03-ns get pvc q03-pvc -o jsonpath="{.spec.volumeName}")" && k1 get pv "$v" -o json | jq -e '\''.spec.claimRef.name == "q03-pvc" and .spec.claimRef.namespace == "q03-ns"'\'''
check "2. Provisioned PV has reclaim policy Retain" \
  bash -c 'v="$(k1 -n q03-ns get pvc q03-pvc -o jsonpath="{.spec.volumeName}")" && k1 get pv "$v" -o json | jq -e '\''.spec.persistentVolumeReclaimPolicy == "Retain"'\'''

# 3. Pod
check "3. Pod q03-pod Running with image nginx:1.27-alpine" \
  bash -c 'k1 -n q03-ns get pod q03-pod -o json | jq -e '\''.status.phase == "Running" and .spec.containers[0].image == "nginx:1.27-alpine"'\'''
check "3. Pod q03-pod mounts PVC q03-pvc at /usr/share/nginx/html" \
  bash -c 'k1 -n q03-ns get pod q03-pod -o json | jq -e '\''.spec.containers[0].volumeMounts as $m | .spec.volumes as $vs | [$m[] | select(.mountPath == "/usr/share/nginx/html") | .name as $v | $vs[] | select(.name == $v) | .persistentVolumeClaim.claimName] | index("q03-pvc") != null'\'''
