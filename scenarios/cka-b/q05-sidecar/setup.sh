#!/usr/bin/env bash
# q05 setup — deployment that logs only to a file (idempotent)
_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_here/../../../lib/common.sh"

recreate_ns k1 b05-ns
k1 apply -f - >/dev/null <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: b05-app
  namespace: b05-ns
spec:
  replicas: 1
  selector:
    matchLabels: {app: b05-app}
  template:
    metadata:
      labels: {app: b05-app}
    spec:
      terminationGracePeriodSeconds: 1
      containers:
      - name: app
        image: busybox:1.36
        command:
        - sh
        - -c
        - mkdir -p /var/log/app; while true; do echo "$(date) b05 heartbeat" >> /var/log/app/app.log; sleep 3; done
YAML
