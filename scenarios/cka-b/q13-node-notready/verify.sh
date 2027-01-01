#!/usr/bin/env bash
# q13 verify — checks are numbered after the subtasks in question.md
_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_here/../../../lib/common.sh"

N="$(node_container cluster2-master1)"

kubelet_stable() {
  local a b
  ksshx cluster2-master1 systemctl is-active kubelet || return 1
  a="$(ksshx cluster2-master1 systemctl show kubelet -p MainPID --value)"
  sleep 5
  b="$(ksshx cluster2-master1 systemctl show kubelet -p MainPID --value)"
  [ "$a" != 0 ] && [ "$a" = "$b" ]
}
kubelet_enabled() { ksshx cluster2-master1 systemctl is-enabled kubelet; }
node_ready() { kubelet_stable && k2 wait --for=condition=Ready "node/$N" --timeout=30s; }
pod_running() { node_ready && k2 -n b13-ns wait --for=condition=Ready pod/b13-check --timeout=60s; }

check "1. The kubelet runs and does not restart over and over" kubelet_stable
check "2. The kubelet starts automatically after a reboot" kubelet_enabled
check "3. The node of cluster2 is Ready" node_ready
check "3. Pod b13-check is Running" pod_running
