#!/usr/bin/env bash
# q14 verify — one check per numbered subtask in question.md
_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_here/../../../lib/common.sh"

# 1. Ingress class, host and backend
check "1. Ingress q14-ing uses class nginx and host q14.app" \
  bash -c 'k1 -n q14-ns get ingress q14-ing -o json | jq -e '\''.spec.ingressClassName == "nginx" and (.spec.rules[] | select(.host == "q14.app")) != null'\'''
check "1. Ingress q14-ing routes / (Prefix) to q14-svc:80" \
  bash -c 'k1 -n q14-ns get ingress q14-ing -o json | jq -e '\''.spec.rules[0].http.paths[0].path == "/" and .spec.rules[0].http.paths[0].pathType == "Prefix" and .spec.rules[0].http.paths[0].backend.service.name == "q14-svc" and .spec.rules[0].http.paths[0].backend.service.port.number == 80'\'''

# 2. TLS secret with valid structure
check "2. Secret q14-tls is type kubernetes.io/tls with tls.crt and tls.key" \
  bash -c 'k1 -n q14-ns get secret q14-tls -o json | jq -e '\''.type == "kubernetes.io/tls" and .data["tls.crt"] != null and .data["tls.key"] != null'\'''
check "2. q14-tls certificate is valid for q14.app" \
  bash -c "k1 -n q14-ns get secret q14-tls -o json | jq -r '.data[\"tls.crt\"]' | base64 -d | openssl x509 -noout -subject 2>/dev/null | grep -q q14.app"

# 3. TLS Ingress references the secret
check "3. Ingress q14-ing-tls uses TLS secret q14-tls for host q14.app" \
  bash -c 'k1 -n q14-ns get ingress q14-ing-tls -o json | jq -e '\''.spec.ingressClassName == "nginx" and (.spec.tls[] | select(.hosts | index("q14.app")) | .secretName == "q14-tls") != null and (.spec.rules[] | select(.host == "q14.app")) != null'\'''
