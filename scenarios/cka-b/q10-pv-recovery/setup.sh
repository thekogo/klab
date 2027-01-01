#!/usr/bin/env bash
# q10 setup — Released PV with data, manifest without volume, bound scratch PVC (idempotent)
_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_here/../../../lib/common.sh"

rm -rf /tmp/klab-b10
mkdir -p /tmp/klab-b10

recreate_ns k1 b10-ns
# PVs with reclaim policy Retain outlive the namespace
k1 delete pv b10-pv --ignore-not-found --timeout=60s >/dev/null 2>&1
k1 get pv -o json | jq -r '.items[] | select(.spec.claimRef.namespace == "b10-ns") | .metadata.name' \
  | xargs -r kubectl --context "$CTX1" delete pv --timeout=60s >/dev/null 2>&1

# /var/lib instead of /tmp: /tmp on kind nodes is a tmpfs, wiped on node restart
ksshx cluster1-worker2 sh -c 'rm -rf /var/lib/klab-b10 && mkdir -p /var/lib/klab-b10 && printf "order-1001 paid\norder-1002 shipped\norder-1003 open\n" > /var/lib/klab-b10/orders.txt'

k1 apply -f - >/dev/null <<YAML
apiVersion: v1
kind: PersistentVolume
metadata:
  name: b10-pv
spec:
  capacity: {storage: 256Mi}
  accessModes: ["ReadWriteOnce"]
  persistentVolumeReclaimPolicy: Retain
  storageClassName: b10-manual
  hostPath: {path: /var/lib/klab-b10}
  nodeAffinity:
    required:
      nodeSelectorTerms:
      - matchExpressions:
        - {key: kubernetes.io/hostname, operator: In, values: ["$(node_container cluster1-worker2)"]}
---
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: b10-orders-data
  namespace: b10-ns
spec:
  storageClassName: b10-manual
  accessModes: ["ReadWriteOnce"]
  resources: {requests: {storage: 200Mi}}
---
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: b10-scratch
  namespace: b10-ns
spec:
  storageClassName: standard
  accessModes: ["ReadWriteOnce"]
  resources: {requests: {storage: 50Mi}}
---
apiVersion: v1
kind: Pod
metadata:
  name: b10-scratch
  namespace: b10-ns
spec:
  terminationGracePeriodSeconds: 1
  containers:
  - name: c
    image: busybox:1.36
    command: ["sleep", "infinity"]
    volumeMounts: [{name: v, mountPath: /scratch}]
  volumes:
  - name: v
    persistentVolumeClaim: {claimName: b10-scratch}
YAML
k1 -n b10-ns wait --for=jsonpath='{.status.phase}'=Bound pvc/b10-orders-data pvc/b10-scratch --timeout=120s >/dev/null
# the accident
k1 -n b10-ns delete pvc b10-orders-data >/dev/null
k1 wait --for=jsonpath='{.status.phase}'=Released pv/b10-pv --timeout=60s >/dev/null

cat > /tmp/klab-b10/orders.yaml <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: b10-orders
  namespace: b10-ns
spec:
  replicas: 1
  selector:
    matchLabels:
      app: b10-orders
  template:
    metadata:
      labels:
        app: b10-orders
    spec:
      containers:
      - name: orders
        image: busybox:1.36
        command: ["sleep", "infinity"]
        volumeMounts:
        - name: data
          mountPath: /data
      volumes:
      - name: data
        persistentVolumeClaim:
          claimName: ""
YAML
