#!/usr/bin/env bash
# q06 verify — one check per numbered subtask in question.md
_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_here/../../../lib/common.sh"

check "1. Deployment q06-deploy exists with 3 replicas of nginx:1.29-alpine" \
  bash -c 'k1 -n q06-ns get deploy q06-deploy -o json | jq -e '\''.spec.replicas == 3 and any(.spec.template.spec.containers[]; .image == "nginx:1.29-alpine")'\'''

check "2. Pods tolerate taint q06-role=worker:NoSchedule" \
  bash -c 'k1 -n q06-ns get deploy q06-deploy -o json | jq -e '\''.spec.template.spec.tolerations != null and any(.spec.template.spec.tolerations[]; .key == "q06-role" and .effect == "NoSchedule" and (.operator == "Exists" or .value == "worker"))'\'''

check "2. Pods use nodeSelector kubernetes.io/hostname=cluster1-worker" \
  bash -c 'k1 -n q06-ns get deploy q06-deploy -o json | jq -e '\''.spec.template.spec.nodeSelector["kubernetes.io/hostname"] == "cluster1-worker"'\'''

check "2. All 3 pods are Running" \
  bash -c 'k1 -n q06-ns get pods -l app=q06-deploy -o json | jq -e '\''.items | map(select(.metadata.deletionTimestamp == null)) | (length == 3) and all(.[]; .status.phase == "Running")'\'''

check "2. All pods scheduled on cluster1-worker only" \
  bash -c 'k1 -n q06-ns get pods -l app=q06-deploy -o json | jq -e '\''.items | map(select(.metadata.deletionTimestamp == null)) | (length == 3) and all(.[]; .spec.nodeName == "cluster1-worker")'\'''

check "3. Containers request cpu=50m memory=64Mi" \
  bash -c 'k1 -n q06-ns get deploy q06-deploy -o json | jq -e '\''.spec.template.spec.containers != null and all(.spec.template.spec.containers[]; .resources.requests.cpu == "50m" and .resources.requests.memory == "64Mi")'\'''

check "3. Containers limit cpu=100m memory=128Mi" \
  bash -c 'k1 -n q06-ns get deploy q06-deploy -o json | jq -e '\''.spec.template.spec.containers != null and all(.spec.template.spec.containers[]; .resources.limits.cpu == "100m" and .resources.limits.memory == "128Mi")'\'''
