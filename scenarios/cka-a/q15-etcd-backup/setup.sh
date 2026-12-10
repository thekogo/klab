#!/usr/bin/env bash
# q15 setup — ensure etcdctl/etcdutl on cluster2-master1, clean previous answers (idempotent)
_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_here/../../../lib/common.sh"

if ! ksshx cluster2-master1 sh -c 'command -v etcdctl >/dev/null'; then
  img=$(k2 -n kube-system get pod -l component=etcd -o jsonpath='{.items[0].spec.containers[0].image}')
  cid=$(docker create "$img")
  docker cp "$cid":/usr/local/bin/etcdctl /tmp/q15-etcdctl && docker cp "$cid":/usr/local/bin/etcdutl /tmp/q15-etcdutl && docker rm "$cid" >/dev/null
  docker cp /tmp/q15-etcdctl cluster2-control-plane:/usr/local/bin/etcdctl
  docker cp /tmp/q15-etcdutl  cluster2-control-plane:/usr/local/bin/etcdutl
  ksshx cluster2-master1 chmod 755 /usr/local/bin/etcdctl /usr/local/bin/etcdutl
fi

# clean any previous solution state
ksshx cluster2-master1 sh -c 'rm -rf /var/lib/backup /tmp/q15-restore'
