#!/usr/bin/env bash
# q13 verify — one check per numbered subtask in question.md
_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_here/../../../lib/common.sh"

# 1. kube-scheduler manifest restored on the control-plane node
check "1. kube-scheduler manifest present at /etc/kubernetes/manifests/ on cluster2-master1" \
  ksshx cluster2-master1 test -f /etc/kubernetes/manifests/kube-scheduler.yaml

# 2. scheduler pod Running in kube-system (allow startup delay after restore)
JQ_SCHED='[.items[].status.phase] | all(. == "Running") and length > 0'
check "2. kube-scheduler pod is Running in kube-system" \
  bash -c "for i in \$(seq 1 30); do k2 -n kube-system get pod -l component=kube-scheduler -o json 2>/dev/null | jq -e '$JQ_SCHED' >/dev/null && exit 0; sleep 2; done; exit 1"

# 3. fresh test pod becomes Running (scheduler works again)
check "3. New pod q13-verify-pod becomes Running (scheduler works)" \
  bash -c 'k2 -n q13-ns delete pod q13-verify-pod --ignore-not-found --force --grace-period=0 >/dev/null 2>&1; k2 -n q13-ns run q13-verify-pod --image=busybox:1.36 --restart=Never -- sleep 300 >/dev/null; for i in $(seq 1 60); do p=$(k2 -n q13-ns get pod q13-verify-pod -o json 2>/dev/null | jq -r .status.phase 2>/dev/null); [ "$p" = Running ] && exit 0; sleep 2; done; exit 1'

# cleanup the test pod
k2 -n q13-ns delete pod q13-verify-pod --ignore-not-found --force --grace-period=0 >/dev/null 2>&1
