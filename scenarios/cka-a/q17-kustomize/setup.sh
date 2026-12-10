#!/usr/bin/env bash
# q17 setup — write base manifests on the host, create namespace (idempotent)
_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_here/../../../lib/common.sh"

# clean any previous base/overlay, then recreate the pristine base
rm -rf /tmp/klab-q17
mkdir -p /tmp/klab-q17/base

cat >/tmp/klab-q17/base/kustomization.yaml <<'EOF'
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources:
- deployment.yaml
- service.yaml
EOF

cat >/tmp/klab-q17/base/deployment.yaml <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: q17-app
  labels:
    app: q17-app
    tier: backend
spec:
  replicas: 2
  selector:
    matchLabels:
      app: q17-app
  template:
    metadata:
      labels:
        app: q17-app
        tier: backend
    spec:
      containers:
      - name: q17-app
        image: nginx:1.29-alpine
        ports:
        - containerPort: 80
EOF

cat >/tmp/klab-q17/base/service.yaml <<'EOF'
apiVersion: v1
kind: Service
metadata:
  name: q17-app
  labels:
    app: q17-app
    tier: backend
spec:
  type: ClusterIP
  selector:
    app: q17-app
  ports:
  - port: 80
    targetPort: 80
EOF

k1 delete ns q17-ns --ignore-not-found --wait=false >/dev/null 2>&1
# wait for the namespace to fully terminate before recreating it
for _ in $(seq 1 60); do
  k1 get ns q17-ns >/dev/null 2>&1 || break
  sleep 1
done
k1 create ns q17-ns >/dev/null 2>&1 || { sleep 5; k1 create ns q17-ns >/dev/null; }
