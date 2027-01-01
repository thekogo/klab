#!/usr/bin/env bash
# q06 setup — priority classes and a deployment without priority (idempotent)
_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_here/../../../lib/common.sh"

recreate_ns k1 b06-ns
k1 delete priorityclass b06-high b06-platform b06-batch --ignore-not-found >/dev/null 2>&1
k1 create priorityclass b06-platform --value=730000 --description="platform services" >/dev/null
k1 create priorityclass b06-batch --value=1000 --description="batch jobs" >/dev/null
k1 -n b06-ns create deployment b06-api --image=nginx:1.29-alpine --replicas=2 >/dev/null
