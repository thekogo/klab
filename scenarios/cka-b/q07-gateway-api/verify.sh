#!/usr/bin/env bash
# q07 verify — checks are numbered after the subtasks in question.md
_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_here/../../../lib/common.sh"

gw() { k1 -n b07-ns get gateways.gateway.networking.k8s.io b07-gateway -o json | jq -e "$1"; }
rt() { k1 -n b07-ns get httproutes.gateway.networking.k8s.io b07-route -o json | jq -e "$1"; }

gw_listener() {
  gw '.spec.gatewayClassName == "b07-gc" and (.spec.listeners | length) == 1
    and (.spec.listeners[0] | .name == "https" and .protocol == "HTTPS" and .port == 443 and .hostname == "shop.b07.example"
      and (.allowedRoutes.namespaces.from // "Same") == "Same")'
}
gw_tls() { gw '.spec.listeners[0].tls | (.mode // "Terminate") == "Terminate" and any(.certificateRefs[]; .name == "b07-shop-cert")'; }
rt_attached() {
  rt '(.spec.hostnames == ["shop.b07.example"]) and any(.spec.parentRefs[]; .name == "b07-gateway" and .sectionName == "https")'
}
# a rule without matches defaults to PathPrefix /
rt_root() {
  rt 'any(.spec.rules[]; any((.matches // [{path: {type: "PathPrefix", value: "/"}}])[]; .path.type == "PathPrefix" and .path.value == "/")
    and (.backendRefs | length) == 1 and .backendRefs[0].name == "b07-web" and .backendRefs[0].port == 80)'
}
rt_api() {
  rt 'any(.spec.rules[]; any(.matches[]?; .path.type == "PathPrefix" and .path.value == "/api")
    and ([.backendRefs[] | {name, port, weight: (.weight // 1)}] | (map(.weight) | add) as $t
      | length == 2 and all(.[]; .port == 8080)
        and any(.[]; .name == "b07-api-v1" and .weight * 100 == 80 * $t)
        and any(.[]; .name == "b07-api-v2" and .weight * 100 == 20 * $t)))'
}
ing_gone() { k1 get ns b07-ns && rt . && [ -z "$(k1 -n b07-ns get ingress -o name)" ]; }

check "1. Gateway b07-gateway has the HTTPS listener for the Ingress hostname" gw_listener
check "1. The listener terminates TLS with the Secret of the Ingress" gw_tls
check "2. HTTPRoute b07-route is attached to listener https for the hostname" rt_attached
check "2. Path prefix / goes to b07-web:80" rt_root
check "3. Path prefix /api is split 80/20 between b07-api-v1 and b07-api-v2" rt_api
check "4. The Ingress is deleted and replaced by the HTTPRoute" ing_gone
