#!/usr/bin/env bash
# q13 setup — restore kube-scheduler manifest if broken (idempotent), then break it again
_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_here/../../../lib/common.sh"

k2 delete ns q13-ns --ignore-not-found --wait=false >/dev/null 2>&1
for _ in $(seq 1 60); do k2 get ns q13-ns >/dev/null 2>&1 || break; sleep 2; done
k2 create ns q13-ns >/dev/null

# restore first so re-runs after a solved question converge to the broken state cleanly
ksshx cluster2-master1 sh -c '[ -f /tmp/q13-kube-scheduler.yaml ] && cp /tmp/q13-kube-scheduler.yaml /etc/kubernetes/manifests/kube-scheduler.yaml || true'

# wait until the scheduler pod is back before breaking it again
for _ in $(seq 1 60); do
  if k2 -n kube-system get pod -l component=kube-scheduler -o json 2>/dev/null \
       | jq -e '(.items | length) > 0 and ([.items[].status.phase] | all(. == "Running"))' >/dev/null; then
    break
  fi
  sleep 2
done

# break: move the static pod manifest away
ksshx cluster2-master1 sh -c 'cp /etc/kubernetes/manifests/kube-scheduler.yaml /tmp/q13-kube-scheduler.yaml && rm /etc/kubernetes/manifests/kube-scheduler.yaml'

# wait until the scheduler pod is actually gone so the broken state is visible
for _ in $(seq 1 90); do
  if k2 -n kube-system get pod -l component=kube-scheduler -o json 2>/dev/null | jq -e 'length > 0' >/dev/null; then
    sleep 2
  else
    break
  fi
done
