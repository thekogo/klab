#!/usr/bin/env bash
# q14 setup — httpd deployment + service that an Ingress should route to
_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_here/../../../lib/common.sh"

k1 delete ns q14-ns --ignore-not-found --wait=false >/dev/null 2>&1
for _ in $(seq 1 60); do k1 get ns q14-ns >/dev/null 2>&1 || break; sleep 2; done
k1 create ns q14-ns >/dev/null

kubectl apply --context "$CTX1" -n q14-ns -f - >/dev/null <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: q14-deploy
  namespace: q14-ns
spec:
  replicas: 2
  selector:
    matchLabels:
      app: q14-web
  template:
    metadata:
      labels:
        app: q14-web
    spec:
      containers:
      - name: web
        image: httpd:2.4-alpine
        ports:
        - containerPort: 80
---
apiVersion: v1
kind: Service
metadata:
  name: q14-svc
  namespace: q14-ns
spec:
  selector:
    app: q14-web
  ports:
  - port: 80
    targetPort: 80
EOF
