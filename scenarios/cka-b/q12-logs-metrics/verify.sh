#!/usr/bin/env bash
# q12 verify — checks are numbered after the subtasks in question.md
_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_here/../../../lib/common.sh"

errors_ok() {
  [ "$(cat /tmp/klab-b12/errors.log)" = "ERROR code=5021 gateway timeout order=1001
ERROR code=5044 card service unreachable order=1007" ]
}
crash_ok() { grep -q 'FATAL license token KLAB-7431 rejected' /tmp/klab-b12/crash.log && ! grep -q fallback /tmp/klab-b12/crash.log; }
top_ok() { [ "$(sed 's|^pod/||' /tmp/klab-b12/top-cpu.txt | xargs)" = b12-worker-8d2e ]; }
image_ok() { k1 -n b12-ns get deploy b12-orders -o json | jq -e '.spec.template.spec.containers[0].image == "nginx:1.29-alpine"'; }
orders_ok() {
  k1 -n b12-ns get deploy b12-orders -o json | jq -e '.spec.replicas == 2 and any(.spec.template.spec.containers[0].env[]; .name == "DB_HOST"
      and .valueFrom.configMapKeyRef.name == "b12-orders-config" and .valueFrom.configMapKeyRef.key == "DB_HOST")' \
    && k1 -n b12-ns get cm b12-orders-config -o json | jq -e '.data == {"DB_HOST": "b12-db.b12-ns.svc"}' \
    && k1 -n b12-ns rollout status deploy/b12-orders --timeout=30s
}

check "1. errors.log contains exactly the ERROR lines" errors_ok
check "2. crash.log is the log of the crashed container instance" crash_ok
check "3. top-cpu.txt names the pod with the highest CPU usage" top_ok
check "4. b12-orders uses a valid nginx:1.29-alpine image" image_ok
check "4. b12-orders reads DB_HOST from the unchanged ConfigMap; 2 replicas available" orders_ok
