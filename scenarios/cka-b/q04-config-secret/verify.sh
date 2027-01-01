#!/usr/bin/env bash
# q04 verify — checks are numbered after the subtasks in question.md
_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_here/../../../lib/common.sh"

F=/tmp/klab-b04/app.properties
ex() { k1 -n b04-ns exec b04-app -- "$@"; }

cm_ok() {
  [ -s $F ] && k1 -n b04-ns get cm b04-config -o json \
    | jq -e --rawfile f $F '.data.APP_MODE == "production" and (.data["app.properties"] | rtrimstr("\n")) == ($f | rtrimstr("\n"))'
}
secret_ok() {
  k1 -n b04-ns get secret b04-secret -o json | jq -e '.type == "Opaque"
    and (.data.DB_USER | @base64d) == "klab" and (.data.DB_PASSWORD | @base64d) == "S3cure-b04!"'
}
env_ok() {
  k1 -n b04-ns get pod b04-app -o json | jq -e '.spec.containers[0].env as $e
    | any($e[]; .name == "APP_MODE" and .valueFrom.configMapKeyRef.name == "b04-config")
      and any($e[]; .name == "DB_PASSWORD" and .valueFrom.secretKeyRef.name == "b04-secret")' \
    && [ "$(ex printenv APP_MODE)" = production ] && [ "$(ex printenv DB_PASSWORD)" = 'S3cure-b04!' ]
}
file_ok() {
  [ "$(ex cat /etc/app/app.properties)" = "$(cat $F)" ] && [ "$(ex ls /etc/app)" = app.properties ]
}
secret_mount_ok() {
  [ "$(ex cat /etc/db/DB_USER)" = klab ] && [ "$(ex stat -L -c %a /etc/db/DB_PASSWORD)" = 400 ] \
    && k1 -n b04-ns get pod b04-app -o json | jq -e 'any(.spec.containers[0].volumeMounts[]; .mountPath == "/etc/db" and .readOnly == true)'
}
flags_ok() { k1 -n b04-ns get cm b04-flags -o json | jq -e '.immutable == true and .data.FEATURE_X == "on"'; }
web_sees_it() {
  local pods p
  k1 -n b04-ns rollout status deploy/b04-web --timeout=30s || return 1
  pods="$(k1 -n b04-ns get pods -l app=b04-web -o json | jq -r '.items[] | select(.metadata.deletionTimestamp == null) | .metadata.name')"
  [ -n "$pods" ] || return 1
  for p in $pods; do [ "$(k1 -n b04-ns exec "$p" -- printenv FEATURE_X)" = on ] || return 1; done
}

check "1. ConfigMap b04-config has APP_MODE and app.properties" cm_ok
check "2. Secret b04-secret has DB_USER and DB_PASSWORD" secret_ok
check "3. b04-app gets APP_MODE and DB_PASSWORD by reference" env_ok
check "3. Only app.properties is mounted in /etc/app" file_ok
check "3. Secret is mounted read-only at /etc/db with mode 0400" secret_mount_ok
check "4. ConfigMap b04-flags is immutable with FEATURE_X=on" flags_ok
check "4. All b04-web pods see FEATURE_X=on" web_sees_it
