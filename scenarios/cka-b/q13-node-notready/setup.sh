#!/usr/bin/env bash
# q13 setup — repair the kubelet, then break it again (idempotent)
_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_here/../../../lib/common.sh"

C=/var/lib/kubelet/config.yaml
N="$(node_container cluster2-master1)"

# repair first, so reruns start from a healthy node
ksshx cluster2-master1 sh -c "sed -i 's#/etc/kubernetes/pki/ca-cluster2.crt#/etc/kubernetes/pki/ca.crt#' $C
  systemctl enable kubelet; systemctl reset-failed kubelet; systemctl restart kubelet" >/dev/null 2>&1
k2 wait --for=condition=Ready "node/$N" --timeout=120s >/dev/null || exit 1
recreate_ns k2 b13-ns
for _ in $(seq 1 30); do k2 -n b13-ns get sa default >/dev/null 2>&1 && break; sleep 1; done

# break: CA file that does not exist, service stopped and disabled
ksshx cluster2-master1 sh -c "sed -i 's#/etc/kubernetes/pki/ca.crt#/etc/kubernetes/pki/ca-cluster2.crt#' $C
  systemctl stop kubelet; systemctl disable kubelet" >/dev/null 2>&1

# nodeName skips the scheduler, so the pod depends on the kubelet only
k2 apply -f - >/dev/null <<YAML
apiVersion: v1
kind: Pod
metadata:
  name: b13-check
  namespace: b13-ns
spec:
  nodeName: $N
  terminationGracePeriodSeconds: 1
  tolerations: [{operator: Exists}]
  containers:
  - name: c
    image: busybox:1.36
    command: ["sleep", "infinity"]
YAML

# the control plane needs a moment to notice the missing heartbeats
k2 wait --for=condition=Ready=Unknown "node/$N" --timeout=120s >/dev/null
