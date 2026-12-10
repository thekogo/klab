#!/usr/bin/env bash
# q09 setup — namespace with deployment + deliberately broken Service (idempotent)
_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_here/../../../lib/common.sh"

k1 delete ns q09-ns --ignore-not-found --wait=false >/dev/null 2>&1
for _ in $(seq 1 60); do
  k1 get ns q09-ns >/dev/null 2>&1 || break
  sleep 2
done

k1 create ns q09-ns >/dev/null

cat <<'EOF' | k1 apply -f - >/dev/null
apiVersion: apps/v1
kind: Deployment
metadata:
  name: q09-deploy
  namespace: q09-ns
spec:
  replicas: 3
  selector:
    matchLabels:
      app: q09-web
  template:
    metadata:
      labels:
        app: q09-web
    spec:
      tolerations:
        - key: q06-role      # co-exist with the q06 taint on cluster1-worker
          operator: Exists
          effect: NoSchedule
      containers:
        - name: web
          image: httpd:2.4-alpine
          ports:
            - containerPort: 80
---
apiVersion: v1
kind: Service
metadata:
  name: q09-svc
  namespace: q09-ns
spec:
  selector:
    app: q09-WRONG       # BUG: matches no pods -> no endpoints
  ports:
    - name: http
      port: 80
      targetPort: 8080   # BUG: httpd listens on 80
EOF

k1 -n q09-ns rollout status deployment/q09-deploy --timeout=180s >/dev/null
