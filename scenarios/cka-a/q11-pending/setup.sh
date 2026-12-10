#!/usr/bin/env bash
# q11 setup — PVC with no matching PV + pod stuck Pending; create the hostPath dir on the worker
_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_here/../../../lib/common.sh"

k1 delete ns q11-ns --ignore-not-found --wait=false >/dev/null 2>&1
k1 delete pv q11-pv --ignore-not-found >/dev/null 2>&1
for _ in $(seq 1 60); do k1 get ns q11-ns >/dev/null 2>&1 || break; sleep 2; done
k1 create ns q11-ns >/dev/null

# prepare the directory on the worker node that the PV will point at
ksshx cluster1-worker sh -c 'rm -rf /tmp/q11-data && mkdir -p /tmp/q11-data' >/dev/null

kubectl apply --context "$CTX1" -n q11-ns -f - >/dev/null <<'EOF'
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: q11-pvc
  namespace: q11-ns
spec:
  accessModes: ["ReadWriteOnce"]
  # empty storageClassName: no dynamic provisioning, PV must be created manually
  storageClassName: ""
  resources:
    requests:
      storage: 99Gi
---
apiVersion: v1
kind: Pod
metadata:
  name: q11-pod
  namespace: q11-ns
spec:
  nodeName: cluster1-worker
  containers:
  - name: web
    image: nginx:1.29-alpine
    volumeMounts:
    - name: data
      mountPath: /usr/share/nginx/html
  volumes:
  - name: data
    persistentVolumeClaim:
      claimName: q11-pvc
EOF
