#!/usr/bin/env bash
# q03 verify — checks are numbered after the subtasks in question.md
_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_here/../../../lib/common.sh"

W1="$(node_container cluster1-worker1)"
W2="$(node_container cluster1-worker2)"

# a mirror pod is named <pod>-<node> and carries the kubernetes.io/config.mirror annotation
static_running() {
  k1 -n b03-ns get pod "b03-static-$W1" -o json | jq -e '.metadata.annotations["kubernetes.io/config.mirror"] != null
    and any(.status.conditions[]; .type == "Ready" and .status == "True")'
}
static_spec() {
  k1 -n b03-ns get pod "b03-static-$W1" -o json | jq -e '.metadata.labels.app == "b03-static"
    and (.spec.containers[0] | .image == "nginx:1.29-alpine" and .resources.requests.cpu == "50m" and any(.ports[]?; .containerPort == 80))'
}
svc_spec() {
  k1 -n b03-ns get svc b03-svc -o json | jq -e '.spec.type == "NodePort" and any(.spec.ports[]; .port == 80 and .nodePort == 30803)'
}
svc_answers() { ksshx cluster1-worker2 curl -s -m 5 "http://$W1:30803" | grep -qi nginx; }
legacy_manifest_gone() { ksshx cluster1-worker2 sh -c '! grep -rqs b03-legacy /etc/kubernetes/manifests'; }
legacy_pod_gone() {
  local i out
  for i in $(seq 1 15); do
    out="$(k1 -n b03-ns get pods -o name)" || return 1
    grep -q b03-legacy <<<"$out" || return 0
    sleep 2
  done
  return 1
}
worker2_ready() { k1 get node "$W2" -o json | jq -e 'any(.status.conditions[]; .type == "Ready" and .status == "True")'; }
legacy_removed() { legacy_manifest_gone && legacy_pod_gone && worker2_ready; }

check "1. Static pod b03-static runs on cluster1-worker1" static_running
check "1. b03-static has the requested label, image, port and CPU request" static_spec
check "2. Service b03-svc is a NodePort service on 30803" svc_spec
check "2. The static pod answers on node port 30803" svc_answers
check "3. The b03-legacy pod is gone for good and its node is healthy" legacy_removed
