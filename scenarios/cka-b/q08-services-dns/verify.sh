#!/usr/bin/env bash
# q08 verify — checks are numbered after the subtasks in question.md
_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_here/../../../lib/common.sh"

svc() { k1 -n b08-ns get svc "$1" -o json | jq -e "$2"; }
# addresses of the ready endpoints of a service, one per line
eps() {
  k1 -n b08-ns get endpointslice -l "kubernetes.io/service-name=$1" -o json \
    | jq -r '.items[].endpoints[]? | select(.conditions.ready) | .addresses[]' | sort -u
}

port_ok() {
  k1 -n b08-ns get deploy b08-web -o json | jq -e '.spec.template.spec.containers[] | select(.name == "nginx")
    | any(.ports[]?; .name == "http" and .containerPort == 80 and (.protocol // "TCP") == "TCP")' \
    && k1 -n b08-ns rollout status deploy/b08-web --timeout=30s
}
np_spec() { svc b08-np '.spec.type == "NodePort" and any(.spec.ports[]; .port == 8080 and .nodePort == 30808 and .targetPort == "http")'; }
np_answers() { ksshx cluster1-master1 curl -s -m 5 "http://$(node_container cluster1-worker1):30808" | grep -qi nginx; }
headless_ok() {
  svc b08-headless '.spec.clusterIP == "None" and any(.spec.ports[]; .port == 80)' && [ "$(eps b08-headless | wc -l)" -eq 2 ]
}
dns_file_ok() {
  local ip ips f=/tmp/klab-b08/headless.txt
  ips="$(eps b08-headless)"
  [ -n "$ips" ] && grep -q 'b08-headless.b08-ns.svc.cluster.local' $f || return 1
  for ip in $ips; do grep -qwF "$ip" $f || return 1; done
}
ext_ok() { svc b08-ext '.spec.type == "ExternalName" and (.spec.externalName | rtrimstr(".")) == "example.com"'; }

check "1. Container nginx declares port 80/TCP named http" port_ok
check "2. Service b08-np is a NodePort service that targets the port by name" np_spec
check "2. The app answers on node port 30808" np_answers
check "3. Service b08-headless is headless and selects both pods" headless_ok
check "4. headless.txt contains the addresses of all pods behind b08-headless" dns_file_ok
check "5. Service b08-ext is a CNAME for example.com" ext_ok
