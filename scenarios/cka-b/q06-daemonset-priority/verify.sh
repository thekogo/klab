#!/usr/bin/env bash
# q06 verify — checks are numbered after the subtasks in question.md
_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_here/../../../lib/common.sh"

ds() { k1 -n b06-ns get ds b06-agent -o json | jq -e "$1"; }

ds_everywhere() {
  local nodes i; nodes="$(k1 get nodes -o name | wc -l)"
  for i in $(seq 1 15); do
    ds ".status.desiredNumberScheduled == $nodes and .status.numberReady == $nodes" && return 0
    sleep 2
  done
  return 1
}
ds_spec() {
  ds '.spec.template.spec | (.containers[0] | .image == "busybox:1.36" and .resources.requests.cpu == "10m" and .resources.requests.memory == "16Mi")
    and any(.tolerations[]?; .operator == "Exists" and (.key // "") == "" and (.effect // "") == "")'
}
ds_update() { ds '.spec.updateStrategy | .type == "RollingUpdate" and .rollingUpdate.maxUnavailable == 2'; }
pc_ok() {
  local v; v="$(k1 get priorityclass b06-platform -o jsonpath='{.value}')"
  k1 get priorityclass b06-high -o json | jq -e ".value == ($v - 1) and (.globalDefault // false) == false"
}
api_ok() {
  k1 -n b06-ns get deploy b06-api -o json | jq -e '.spec.template.spec.priorityClassName == "b06-high"' \
    && k1 -n b06-ns rollout status deploy/b06-api --timeout=30s
}
api_pods() {
  local v; v="$(k1 get priorityclass b06-high -o jsonpath='{.value}')"
  [ -n "$v" ] && k1 -n b06-ns get pods -l app=b06-api -o json \
    | jq -e "[.items[] | select(.metadata.deletionTimestamp == null)] | length == 2 and all(.[]; .spec.priority == $v)"
}

check "1. b06-agent is ready on every node" ds_everywhere
check "1. b06-agent has the requested image and requests and tolerates all taints" ds_spec
check "2. b06-agent updates with maxUnavailable 2" ds_update
check "3. PriorityClass b06-high is one below b06-platform and not the default" pc_ok
check "4. Deployment b06-api uses b06-high and is rolled out" api_ok
check "4. The pods of b06-api run with the new priority" api_pods
