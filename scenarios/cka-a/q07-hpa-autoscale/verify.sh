#!/usr/bin/env bash
# q07 verify — one check per numbered subtask in question.md
_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_here/../../../lib/common.sh"

check "1. Deployment q07-deploy containers request cpu=100m" \
  bash -c 'k1 -n q07-ns get deploy q07-deploy -o json | jq -e '\''.spec.template.spec.containers != null and all(.spec.template.spec.containers[]; .resources.requests.cpu == "100m")'\'''

check "2. HPA q07-hpa exists targeting deployment q07-deploy" \
  bash -c 'k1 -n q07-ns get hpa q07-hpa -o json | jq -e '\''.spec.scaleTargetRef.name == "q07-deploy" and .spec.scaleTargetRef.kind == "Deployment"'\'''

check "2. HPA minReplicas=2 maxReplicas=5" \
  bash -c 'k1 -n q07-ns get hpa q07-hpa -o json | jq -e '\''.spec.minReplicas == 2 and .spec.maxReplicas == 5'\'''

check "2. HPA cpu target 40%" \
  bash -c 'k1 -n q07-ns get hpa q07-hpa -o json | jq -e '\''((.spec.metrics[0].resource.name // "cpu") == "cpu") and ((.spec.targetCPUUtilizationPercentage // .spec.metrics[0].resource.target.averageUtilization) == 40)'\'''

check "3. HPA can read pod metrics (currentMetrics populated)" \
  bash -c 'for i in $(seq 1 30); do k1 -n q07-ns get hpa q07-hpa -o json 2>/dev/null | jq -e '\''(.status.currentMetrics | length) > 0'\'' >/dev/null 2>&1 && exit 0; sleep 3; done; exit 1'

check "3. HPA condition AbleToScale=True" \
  bash -c 'for i in $(seq 1 30); do k1 -n q07-ns get hpa q07-hpa -o json 2>/dev/null | jq -e '\''any(.status.conditions[]?; .type == "AbleToScale" and .status == "True")'\'' >/dev/null 2>&1 && exit 0; sleep 3; done; exit 1'
