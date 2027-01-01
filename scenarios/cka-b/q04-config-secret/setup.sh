#!/usr/bin/env bash
# q04 setup — properties file, immutable ConfigMap and its consumer (idempotent)
_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_here/../../../lib/common.sh"

rm -rf /tmp/klab-b04
mkdir -p /tmp/klab-b04
printf 'server.port=8080\ncache.ttl=300\nregion=ap-southeast-7\n' > /tmp/klab-b04/app.properties

recreate_ns k1 b04-ns
k1 apply -f - >/dev/null <<'YAML'
apiVersion: v1
kind: ConfigMap
metadata:
  name: b04-flags
  namespace: b04-ns
immutable: true
data:
  FEATURE_X: "off"
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: b04-web
  namespace: b04-ns
spec:
  replicas: 2
  selector:
    matchLabels: {app: b04-web}
  template:
    metadata:
      labels: {app: b04-web}
    spec:
      terminationGracePeriodSeconds: 1
      containers:
      - name: web
        image: nginx:1.29-alpine
        envFrom:
        - configMapRef:
            name: b04-flags
YAML
