#!/usr/bin/env bash
# q12 setup — pod with a livenessProbe pointed at the wrong port (restart loop)
_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_here/../../../lib/common.sh"

k1 delete ns q12-ns --ignore-not-found --wait=false >/dev/null 2>&1
for _ in $(seq 1 60); do k1 get ns q12-ns >/dev/null 2>&1 || break; sleep 2; done
k1 create ns q12-ns >/dev/null

kubectl apply --context "$CTX1" -n q12-ns -f - >/dev/null <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: q12-pod
  namespace: q12-ns
  labels:
    app: q12-app
spec:
  containers:
  - name: web
    image: nginx:1.29-alpine
    ports:
    - containerPort: 80
    livenessProbe:
      httpGet:
        path: /
        port: 81
      initialDelaySeconds: 3
      periodSeconds: 5
EOF

# give the probe time to fail several times so the restart loop is clearly visible
sleep 30
