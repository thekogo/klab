#!/usr/bin/env bash
# q08 verify — one check per numbered subtask in question.md
_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_here/../../../lib/common.sh"

check "1. NetworkPolicy q08-backend-policy selects app=backend" \
  bash -c 'k1 -n q08-ns get networkpolicy q08-backend-policy -o json | jq -e '\''.spec.podSelector.matchLabels.app == "backend"'\'''

check "1. q08-backend-policy allows ingress ONLY from app=frontend on port 80" \
  bash -c 'k1 -n q08-ns get networkpolicy q08-backend-policy -o json | jq -e '\''.spec.ingress != null and (.spec.ingress | length >= 1) and all(.spec.ingress[]; all(.from[]?; (.podSelector.matchLabels.app // "") == "frontend") and any(.ports[]?; (.port == 80) and ((.protocol // "TCP") == "TCP")))'\'''

check "2. q08-dns-policy selects all pods in q08-ns" \
  bash -c 'k1 -n q08-ns get networkpolicy q08-dns-policy -o json | jq -e '\''.spec.podSelector.matchLabels == null'\'''

check "2. q08-dns-policy allows DNS egress udp+tcp 53 to kube-dns" \
  bash -c 'k1 -n q08-ns get networkpolicy q08-dns-policy -o json | jq -e '\''.spec.egress != null and any(.spec.egress[]; any(.to[]?; ((.namespaceSelector.matchLabels["kubernetes.io/metadata.name"] // "") == "kube-system") and ((.podSelector.matchLabels["k8s-app"] // "") == "kube-dns")) and any(.ports[]?; (.port == 53) and (.protocol == "UDP")) and any(.ports[]?; (.port == 53) and ((.protocol // "TCP") == "TCP")))'\'''

check "3. q08-frontend CAN fetch http://q08-backend-svc" \
  bash -c 'k1 -n q08-ns get networkpolicy q08-backend-policy >/dev/null 2>&1 && k1 -n q08-ns exec q08-frontend -- wget -qO- -T3 -t1 http://q08-backend-svc >/dev/null 2>&1'

check "3. q08-client CANNOT fetch http://q08-backend-svc (times out)" \
  bash -c 'k1 -n q08-ns get networkpolicy q08-dns-policy >/dev/null 2>&1 && ! k1 -n q08-ns exec q08-client -- wget -qO- -T3 -t1 http://q08-backend-svc >/dev/null 2>&1'
