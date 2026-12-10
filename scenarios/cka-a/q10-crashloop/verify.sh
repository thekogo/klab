#!/usr/bin/env bash
# q10 verify — one check per numbered subtask in question.md
_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_here/../../../lib/common.sh"

# 1. container command was fixed in place (sleep instead of the broken one)
check "1. q10-deploy container command fixed (contains 'sleep 3600')" \
  bash -c 'k1 -n q10-ns get deploy q10-deploy -o json | jq -e '\''.spec.template.spec.containers[0].command | index("sleep 3600") != null'\'''

# 2. pods are Running and ready
check "2. Pods of q10-deploy are Running (containers ready)" \
  bash -c 'k1 -n q10-ns get pods -l app=q10-app -o json | jq -e '\''.items | length == 1 and all(.[]; .status.phase == "Running" and all(.status.containerStatuses[]; .ready == true))'\'''

# 3. rollout complete: deployment reports Available and all replicas ready
check "3. Rollout of q10-deploy is complete (deployment Available)" \
  bash -c 'k1 -n q10-ns get deploy q10-deploy -o json | jq -e '\''.status.readyReplicas == .spec.replicas and ([.status.conditions[] | select(.type == "Available")][0].status == "True")'\'''
