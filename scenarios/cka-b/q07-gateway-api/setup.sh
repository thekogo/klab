#!/usr/bin/env bash
# q07 setup — Gateway API CRDs, GatewayClass and an Ingress to migrate (idempotent)
_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_here/../../../lib/common.sh"

GWAPI_VERSION="v1.7.1"
manifest="$STATE_DIR/gateway-api-$GWAPI_VERSION.yaml"
if [ ! -s "$manifest" ]; then
  curl -fsSL "https://github.com/kubernetes-sigs/gateway-api/releases/download/$GWAPI_VERSION/standard-install.yaml" \
    -o "$manifest.tmp" && mv "$manifest.tmp" "$manifest" || { rm -f "$manifest.tmp"; echo "could not download Gateway API CRDs" >&2; exit 1; }
fi
k1 apply --server-side --force-conflicts -f "$manifest" >/dev/null || exit 1
k1 wait --for=condition=Established crd/gatewayclasses.gateway.networking.k8s.io \
  crd/gateways.gateway.networking.k8s.io crd/httproutes.gateway.networking.k8s.io --timeout=60s >/dev/null

recreate_ns k1 b07-ns

k1 apply -f - >/dev/null <<'YAML'
apiVersion: gateway.networking.k8s.io/v1
kind: GatewayClass
metadata:
  name: b07-gc
spec:
  controllerName: klab.example/gateway-controller
YAML

crt="$(mktemp -d)"
openssl req -x509 -newkey rsa:2048 -nodes -days 365 -subj "/CN=shop.b07.example" \
  -addext "subjectAltName=DNS:shop.b07.example" -keyout "$crt/tls.key" -out "$crt/tls.crt" 2>/dev/null
k1 -n b07-ns create secret tls b07-shop-cert --cert="$crt/tls.crt" --key="$crt/tls.key" >/dev/null
rm -rf "$crt"

for s in b07-web b07-api-v1 b07-api-v2; do
  port=8080; [ "$s" = b07-web ] && port=80
  k1 -n b07-ns create deployment "$s" --image=nginx:1.29-alpine >/dev/null
  k1 -n b07-ns expose deployment "$s" --port="$port" --target-port=80 >/dev/null
done

k1 apply -f - >/dev/null <<'YAML'
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: b07-ing
  namespace: b07-ns
spec:
  ingressClassName: nginx
  tls:
  - hosts: ["shop.b07.example"]
    secretName: b07-shop-cert
  rules:
  - host: shop.b07.example
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: b07-web
            port:
              number: 80
YAML
