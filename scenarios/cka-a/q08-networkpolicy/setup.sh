#!/usr/bin/env bash
# q08 setup — namespace with frontend/backend/client pods + backend svc (idempotent)
_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_here/../../../lib/common.sh"

k1 delete ns q08-ns --ignore-not-found --wait=false >/dev/null 2>&1
for _ in $(seq 1 60); do
  k1 get ns q08-ns >/dev/null 2>&1 || break
  sleep 2
done

k1 create ns q08-ns >/dev/null

cat <<'EOF' | k1 apply -f - >/dev/null
apiVersion: v1
kind: Pod
metadata:
  name: q08-frontend
  namespace: q08-ns
  labels:
    app: frontend
spec:
  tolerations:
    - key: q06-role        # co-exist with the q06 taint on cluster1-worker
      operator: Exists
      effect: NoSchedule
  containers:
    - name: c
      image: nginx:1.29-alpine
---
apiVersion: v1
kind: Pod
metadata:
  name: q08-backend
  namespace: q08-ns
  labels:
    app: backend
spec:
  tolerations:
    - key: q06-role
      operator: Exists
      effect: NoSchedule
  containers:
    - name: c
      image: nginx:1.29-alpine
---
apiVersion: v1
kind: Pod
metadata:
  name: q08-client
  namespace: q08-ns
  labels:
    app: client
spec:
  tolerations:
    - key: q06-role
      operator: Exists
      effect: NoSchedule
  containers:
    - name: c
      image: busybox:1.36
      command: ["sleep", "3600"]
---
apiVersion: v1
kind: Service
metadata:
  name: q08-backend-svc
  namespace: q08-ns
spec:
  selector:
    app: backend
  ports:
    - name: http
      port: 80
      targetPort: 80
EOF

k1 -n q08-ns wait --for=condition=Ready pod --all --timeout=180s >/dev/null
