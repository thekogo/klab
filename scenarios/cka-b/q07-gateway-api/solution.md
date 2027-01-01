# Solution 7 — Migrate from Ingress to Gateway API

All commands against **cluster1**.

## Read the existing Ingress

```bash
kubectl config use-context cluster1
kubectl -n b07-ns get ingress b07-ing -o yaml
# host shop.b07.example, TLS secret b07-shop-cert, / -> b07-web:80
kubectl get gatewayclass
kubectl -n b07-ns get svc
```

## 1. Gateway

The Gateway takes over what the Ingress had under `tls`.

```bash
kubectl apply -f - <<'YAML'
apiVersion: gateway.networking.k8s.io/v1
kind: Gateway
metadata:
  name: b07-gateway
  namespace: b07-ns
spec:
  gatewayClassName: b07-gc
  listeners:
  - name: https
    protocol: HTTPS
    port: 443
    hostname: shop.b07.example
    tls:
      mode: Terminate
      certificateRefs:
      - name: b07-shop-cert
    allowedRoutes:
      namespaces:
        from: Same
YAML
```

## 2–3. HTTPRoute

The HTTPRoute takes over the `rules`. `sectionName` selects the listener. Rule
order does not matter for path prefixes: the longest match wins, so `/api` beats
`/`. Weights are relative, so `8` and `2` would work as well.

```bash
kubectl apply -f - <<'YAML'
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata:
  name: b07-route
  namespace: b07-ns
spec:
  parentRefs:
  - name: b07-gateway
    sectionName: https
  hostnames:
  - shop.b07.example
  rules:
  - matches:
    - path:
        type: PathPrefix
        value: /api
    backendRefs:
    - name: b07-api-v1
      port: 8080
      weight: 80
    - name: b07-api-v2
      port: 8080
      weight: 20
  - matches:
    - path:
        type: PathPrefix
        value: /
    backendRefs:
    - name: b07-web
      port: 80
YAML
```

## 4. Remove the Ingress

```bash
kubectl -n b07-ns get gateway,httproute
kubectl -n b07-ns delete ingress b07-ing
```

On a cluster with a running controller, test the new route before this step.
