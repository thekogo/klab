#!/usr/bin/env bash
# q13 setup — restore kube-scheduler manifest if broken (idempotent), then break it again
_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_here/../../../lib/common.sh"

k2 delete ns q13-ns --ignore-not-found --wait=false >/dev/null 2>&1
for _ in $(seq 1 60); do k2 get ns q13-ns >/dev/null 2>&1 || break; sleep 2; done
k2 create ns q13-ns >/dev/null

# restore first so re-runs after a solved question converge to the broken state cleanly
# (backup lives in /var/backups: /tmp on kind nodes is a tmpfs, wiped on every node restart;
# if manifest and backup are both gone, regenerate the manifest with kubeadm)
ksshx cluster2-master1 sh -c '
  m=/etc/kubernetes/manifests/kube-scheduler.yaml b=/var/backups/q13-kube-scheduler.yaml
  if [ -s "$b" ]; then cp "$b" "$m"
  elif [ ! -s "$m" ]; then kubeadm init phase control-plane scheduler --config /kind/kubeadm.conf
  fi' || exit 1

# wait until the scheduler pod is back before breaking it again
for _ in $(seq 1 60); do
  if k2 -n kube-system get pod -l component=kube-scheduler -o json 2>/dev/null \
       | jq -e '(.items | length) > 0 and ([.items[].status.phase] | all(. == "Running"))' >/dev/null; then
    break
  fi
  sleep 2
done

# break: move the static pod manifest away
ksshx cluster2-master1 sh -c 'mkdir -p /var/backups && cp /etc/kubernetes/manifests/kube-scheduler.yaml /var/backups/q13-kube-scheduler.yaml && rm /etc/kubernetes/manifests/kube-scheduler.yaml' || exit 1

# wait until the scheduler pod is actually gone so the broken state is visible
for _ in $(seq 1 90); do
  if k2 -n kube-system get pod -l component=kube-scheduler -o json 2>/dev/null | jq -e '(.items | length) > 0' >/dev/null; then
    sleep 2
  else
    break
  fi
done
