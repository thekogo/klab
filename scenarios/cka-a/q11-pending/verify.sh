#!/usr/bin/env bash
# q11 verify — one check per numbered subtask in question.md
_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_here/../../../lib/common.sh"

# 1. PV exists with the required spec
check "1. PV q11-pv exists with capacity 99Gi and accessMode ReadWriteOnce" \
  bash -c 'k1 get pv q11-pv -o json | jq -e '\''.spec.capacity.storage == "99Gi" and (.spec.accessModes | index("ReadWriteOnce") != null)'\'''
check "1. PV q11-pv is a hostPath volume at /tmp/q11-data" \
  bash -c 'k1 get pv q11-pv -o json | jq -e '\''.spec.hostPath.path == "/tmp/q11-data"'\'''

# 2. PVC Bound to q11-pv
check "2. PVC q11-pvc is Bound to q11-pv" \
  bash -c 'k1 -n q11-ns get pvc q11-pvc -o json | jq -e '\''.status.phase == "Bound" and .spec.volumeName == "q11-pv"'\'''

# 3. Pod Running
check "3. Pod q11-pod is Running" \
  bash -c 'k1 -n q11-ns get pod q11-pod -o json | jq -e '\''.status.phase == "Running"'\'''
