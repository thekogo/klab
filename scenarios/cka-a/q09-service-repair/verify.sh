#!/usr/bin/env bash
# q09 verify — one check per numbered subtask in question.md
_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_here/../../../lib/common.sh"

check "1. Service q09-svc selector matches the pods (app=q09-web)" \
  bash -c 'k1 -n q09-ns get svc q09-svc -o json | jq -e '\''.spec.selector.app == "q09-web"'\'''

check "1. Endpoints q09-svc has 3 addresses" \
  bash -c 'k1 -n q09-ns get endpoints q09-svc -o json | jq -e '\''.subsets != null and ([.subsets[].addresses[]?] | length == 3)'\'''

check "2. Service q09-svc targetPort is 80" \
  bash -c 'k1 -n q09-ns get svc q09-svc -o json | jq -e '\''.spec.ports[0].targetPort == 80'\'''

check "3. Debug pod q09-check is Running with busybox:1.36" \
  bash -c 'k1 -n q09-ns get pod q09-check -o json | jq -e '\''.status.phase == "Running" and any(.spec.containers[]; .image == "busybox:1.36")'\'''

check "3. wget from q09-check returns the httpd default page" \
  bash -c 'k1 -n q09-ns exec q09-check -- wget -qO- -T3 http://q09-svc 2>/dev/null | grep -qi "it works"'
