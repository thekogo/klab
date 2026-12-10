#!/usr/bin/env bash
# q17 verify — one check per numbered subtask in question.md
_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_here/../../../lib/common.sh"

# 1. overlay exists and was built without touching the base
check "1. Overlay kustomization exists at /tmp/klab-q17/overlays/prod" \
  test -f /tmp/klab-q17/overlays/prod/kustomization.yaml
check "1. Overlay renders successfully (kubectl kustomize)" \
  bash -c 'cd /tmp/klab-q17/overlays/prod && kubectl kustomize . >/dev/null 2>&1'
check "1. Base deployment was NOT modified (still replicas: 2, overlay exists)" \
  bash -c 'test -f /tmp/klab-q17/overlays/prod/kustomization.yaml && grep -E "^  replicas: 2$" /tmp/klab-q17/base/deployment.yaml'
check "1. Base deployment was NOT modified (no env label leaked into base)" \
  bash -c 'test -f /tmp/klab-q17/overlays/prod/kustomization.yaml && ! grep -q "env:" /tmp/klab-q17/base/deployment.yaml /tmp/klab-q17/base/service.yaml'

# 2. applied result in cluster
check "2. Deployment q17-q17-app exists in ns q17-ns with 4 replicas" \
  bash -c 'k1 -n q17-ns get deploy q17-q17-app -o json | jq -e '\''(.spec.replicas==4) and (.spec.template.spec.containers[0].image=="nginx:1.29-alpine")'\'''
check "2. Deployment q17-q17-app carries labels env=prod AND app=q17-app" \
  bash -c 'k1 -n q17-ns get deploy q17-q17-app -o json | jq -e '\''(.metadata.labels.env=="prod") and (.metadata.labels.app=="q17-app") and (.spec.template.metadata.labels.env=="prod") and (.spec.template.metadata.labels.app=="q17-app")'\'''
check "2. Service q17-q17-app exists in ns q17-ns" \
  k1 -n q17-ns get service q17-q17-app
check "2. Service q17-q17-app carries label env=prod" \
  bash -c 'k1 -n q17-ns get svc q17-q17-app -o json | jq -e '\''(.metadata.labels.env=="prod") and (.spec.ports[0].port==80)'\'''
