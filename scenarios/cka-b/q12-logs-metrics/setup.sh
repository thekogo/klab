#!/usr/bin/env bash
# q12 setup — pods with logs to search, CPU load and a doubly broken deployment (idempotent)
_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_here/../../../lib/common.sh"

rm -rf /tmp/klab-b12
mkdir -p /tmp/klab-b12

recreate_ns k1 b12-ns
k1 apply -f - >/dev/null <<'YAML'
apiVersion: v1
kind: Pod
metadata:
  name: b12-checkout
  namespace: b12-ns
spec:
  terminationGracePeriodSeconds: 1
  containers:
  - name: web
    image: busybox:1.36
    command: ["sh", "-c", "echo 'INFO web started'; echo 'WARN slow client'; sleep infinity"]
  - name: payment
    image: busybox:1.36
    command:
    - sh
    - -c
    - |
      echo "INFO payment started"
      echo "ERROR code=5021 gateway timeout order=1001"
      echo "INFO retry order=1001"
      echo "ERROR code=5044 card service unreachable order=1007"
      echo "INFO queue drained"
      sleep infinity
  - name: cache
    image: busybox:1.36
    command: ["sh", "-c", "echo 'INFO cache warm, 0 errors'; sleep infinity"]
---
apiVersion: v1
kind: Pod
metadata:
  name: b12-flaky
  namespace: b12-ns
spec:
  terminationGracePeriodSeconds: 1
  containers:
  - name: app
    image: busybox:1.36
    command:
    - sh
    - -c
    - |
      if [ ! -f /state/crashed ]; then
        touch /state/crashed
        echo "starting b12-flaky"
        echo "FATAL license token KLAB-7431 rejected"
        exit 1
      fi
      echo "starting b12-flaky with fallback license"
      sleep infinity
    volumeMounts:
    - {name: state, mountPath: /state}
  volumes:
  - name: state
    emptyDir: {}
---
apiVersion: v1
kind: ConfigMap
metadata:
  name: b12-orders-config
  namespace: b12-ns
data:
  DB_HOST: b12-db.b12-ns.svc
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: b12-orders
  namespace: b12-ns
spec:
  replicas: 2
  selector:
    matchLabels: {app: b12-orders}
  template:
    metadata:
      labels: {app: b12-orders}
    spec:
      terminationGracePeriodSeconds: 1
      containers:
      - name: orders
        image: nginx:1.29-alpnie
        env:
        - name: DB_HOST
          valueFrom:
            configMapKeyRef: {name: b12-orders-config, key: DATABASE_HOST}
YAML

# three workers, exactly one of them burns CPU (capped at 200m)
for w in 5c1f 8d2e f07b; do
  cmd='sleep infinity'; [ "$w" = 8d2e ] && cmd='while :; do :; done'
  k1 apply -f - >/dev/null <<YAML
apiVersion: v1
kind: Pod
metadata:
  name: b12-worker-$w
  namespace: b12-ns
  labels: {app: b12-worker}
spec:
  terminationGracePeriodSeconds: 1
  containers:
  - name: worker
    image: busybox:1.36
    command: ["sh", "-c", "$cmd"]
    resources:
      requests: {cpu: 10m, memory: 8Mi}
      limits: {cpu: 200m, memory: 32Mi}
YAML
done
