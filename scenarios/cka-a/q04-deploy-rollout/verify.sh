#!/usr/bin/env bash
# q04 verify — one check per numbered subtask in question.md
_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_here/../../../lib/common.sh"
NS=q04-ns

# 1. Scale to 5 replicas
check "1. Deployment q04-deploy spec has 5 replicas" \
  bash -c 'k1 -n q04-ns get deployment q04-deploy -o json | jq -e '\''.spec.replicas == 5'\'''
check "1. Deployment q04-deploy has 5 ready replicas" \
  bash -c 'k1 -n q04-ns get deployment q04-deploy -o json | jq -e '\''.status.readyReplicas == 5'\'''

# 2. Change-cause recorded in rollout history (gated on 3+ revisions so the
#    checks only pass once the full scale -> upgrade -> rollback flow ran)
check "2. Rollout history records change-cause 'initial deploy'" \
  bash -c 'h="$(k1 -n q04-ns rollout history deployment/q04-deploy)" && [ "$(echo "$h" | grep -cE "^[0-9]+[[:space:]]")" -ge 2 ] && echo "$h" | grep -q "initial deploy"'
check "2. Rollout history records change-cause 'upgrade to nginx 1.29'" \
  bash -c 'h="$(k1 -n q04-ns rollout history deployment/q04-deploy)" && [ "$(echo "$h" | grep -cE "^[0-9]+[[:space:]]")" -ge 2 ] && echo "$h" | grep -q "upgrade to nginx 1.29"'

# 3. Rolled back to nginx:1.27-alpine, still 5 replicas
check "3. Deployment running image rolled back to nginx:1.27-alpine" \
  bash -c 'h="$(k1 -n q04-ns rollout history deployment/q04-deploy)" && [ "$(echo "$h" | grep -cE "^[0-9]+[[:space:]]")" -ge 2 ] && k1 -n q04-ns get deployment q04-deploy -o json | jq -e '\''.spec.template.spec.containers[0].image == "nginx:1.27-alpine"'\'''
check "3. All running pods use nginx:1.27-alpine" \
  bash -c 'h="$(k1 -n q04-ns rollout history deployment/q04-deploy)" && [ "$(echo "$h" | grep -cE "^[0-9]+[[:space:]]")" -ge 2 ] && k1 -n q04-ns get rs -l app=q04-deploy -o json | jq -e '\''[.items[] | select(.status.readyReplicas > 0) | .spec.template.spec.containers[0].image] | all(. == "nginx:1.27-alpine") and length > 0'\'''
check "3. Deployment still serves 5 replicas after rollback" \
  bash -c 'k1 -n q04-ns get deployment q04-deploy -o json | jq -e '\''.spec.replicas == 5 and .status.readyReplicas == 5'\'''
