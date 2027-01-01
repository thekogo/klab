#!/usr/bin/env bash
# q02 verify — checks are numbered after the subtasks in question.md
_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_here/../../../lib/common.sh"

R=/tmp/klab-b02/rendered.yaml
h() { helm --kube-context "$CTX1" -n b02-ns "$@"; }

installed_with_2() { h get values b02-web --revision 1 -o json | jq -e '.replicaCount == 2'; }
upgraded() {
  h status b02-web -o json | jq -e '.version >= 2 and .info.status == "deployed"' \
    && h get values b02-web -o json | jq -e '.replicaCount == 3 and .image.tag == "1.29-alpine"'
}
web_ready() {
  k1 -n b02-ns get deploy b02-web -o json | jq -e '.spec.template.spec.containers[0].image == "nginx:1.29-alpine"
    and .spec.replicas == 3 and .status.updatedReplicas == 3 and .status.availableReplicas == 3'
}
rolled_back() {
  h history b02-api -o json | jq -e 'last | .revision >= 3 and .status == "deployed" and (.description | startswith("Rollback to"))'
}
api_healthy() {
  k1 -n b02-ns get deploy b02-api -o json | jq -e '.spec.template.spec.containers[0].image == "nginx:1.27-alpine"
    and .status.availableReplicas == .spec.replicas and .status.updatedReplicas == .spec.replicas and (.status.unavailableReplicas // 0) == 0'
}
rendered() {
  kubectl create --dry-run=client --validate=false -f $R -o json \
    | jq -se '[.[] | if .kind == "List" then .items[] else . end]
      | any(.[]; .kind == "Service" and .metadata.name == "b02-preview" and .spec.type == "NodePort")
        and any(.[]; .kind == "Deployment" and .metadata.name == "b02-preview")'
}
not_installed() { [ -s $R ] && ! h status b02-preview && ! k1 -n b02-ns get deploy b02-preview; }

check "1. Release b02-web was installed with 2 replicas" installed_with_2
check "2. Release b02-web was upgraded with the new values" upgraded
check "2. Deployment b02-web runs 3 replicas of nginx:1.29-alpine" web_ready
check "3. Release b02-api was rolled back with Helm" rolled_back
check "3. Deployment b02-api is healthy again" api_healthy
check "4. rendered.yaml contains b02-preview with a NodePort service" rendered
check "4. Release b02-preview is rendered only, not installed" not_installed
