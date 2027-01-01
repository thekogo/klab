#!/usr/bin/env bash
# q11 verify — checks are numbered after the subtasks in question.md
_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_here/../../../lib/common.sh"

reason_ok() { grep -q 'b11-quota' /tmp/klab-b11/reason.txt && grep -q 'must specify' /tmp/klab-b11/reason.txt; }
resources_ok() {
  k1 -n b11-ns get deploy b11-app -o json | jq -e '.spec.template.spec.containers[0].resources
    | .requests.cpu == "100m" and .requests.memory == "64Mi" and .limits.cpu == "200m" and .limits.memory == "128Mi"'
}
available_ok() {
  k1 -n b11-ns rollout status deploy/b11-app --timeout=30s \
    && k1 -n b11-ns get deploy b11-app -o json | jq -e '.spec.replicas == 3 and .status.availableReplicas == 3' \
    && k1 -n b11-ns get quota b11-quota -o json | jq -e '.spec.hard == {"pods": "5", "requests.cpu": "400m", "requests.memory": "256Mi", "limits.cpu": "800m", "limits.memory": "512Mi"}'
}
lr_ok() {
  k1 -n b11-ns get limitrange b11-limits -o json | jq -e 'any(.spec.limits[]; .type == "Container"
    and .defaultRequest.cpu == "50m" and .defaultRequest.memory == "32Mi" and .default.cpu == "100m" and .default.memory == "64Mi")'
}
# the admission plugin records defaults it applied in this annotation
probe_ok() {
  k1 -n b11-ns get pod b11-probe -o json | jq -e '.status.phase == "Running"
    and ((.metadata.annotations["kubernetes.io/limit-ranger"] // "") | contains("request for container"))
    and (.spec.containers[0].resources | .requests.cpu == "50m" and .limits.memory == "64Mi")'
}

check "1. reason.txt contains the error message of the quota" reason_ok
check "2. b11-app has the requested requests and limits" resources_ok
check "2. All 3 replicas are available and the quota is unchanged" available_ok
check "3. LimitRange b11-limits sets the default request and limit" lr_ok
check "4. Pod b11-probe runs with the defaults of the LimitRange" probe_ok
