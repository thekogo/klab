#!/usr/bin/env bash
# q10 setup — namespace + deployment with a broken container command (CrashLoopBackOff)
_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_here/../../../lib/common.sh"

k1 delete ns q10-ns --ignore-not-found --wait=false >/dev/null 2>&1
for _ in $(seq 1 60); do k1 get ns q10-ns >/dev/null 2>&1 || break; sleep 2; done
k1 create ns q10-ns >/dev/null

kubectl apply --context "$CTX1" -n q10-ns -f - >/dev/null <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: q10-deploy
  namespace: q10-ns
spec:
  replicas: 1
  selector:
    matchLabels:
      app: q10-app
  template:
    metadata:
      labels:
        app: q10-app
    spec:
      containers:
      - name: q10-app
        image: busybox:1.36
        command: ["sh", "-c", "sleeo 3600"]
EOF
