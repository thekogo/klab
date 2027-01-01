#!/usr/bin/env bash
# q05 verify — checks are numbered after the subtasks in question.md
_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_here/../../../lib/common.sh"

tpl() { k1 -n b05-ns get deploy b05-app -o json | jq -e ".spec.template.spec | $1"; }

app_mount() {
  tpl 'any(.volumes[]?; .name == "logs" and .emptyDir != null)
    and any(.containers[] | select(.name == "app") | .volumeMounts[]?; .name == "logs" and .mountPath == "/var/log/app")'
}
app_untouched() {
  tpl '(.containers | length) == 1 and (.containers[0] | .name == "app" and .image == "busybox:1.36" and (.command[2] | contains("b05 heartbeat")))
    and (.volumes | length) >= 1'
}
init_ok() {
  tpl '.initContainers[]? | select(.name == "prepare") | .image == "busybox:1.36" and (.restartPolicy // "") != "Always"
    and any(.volumeMounts[]; .name == "logs")'
}
sidecar_ok() {
  tpl '.initContainers[]? | select(.name == "log-shipper") | .image == "busybox:1.36" and .restartPolicy == "Always"
    and any(.volumeMounts[]; .name == "logs")'
}
order_ok() { tpl '[.initContainers[]?.name] | index("prepare") != null and index("log-shipper") != null and index("prepare") < index("log-shipper")'; }
rolled_out() { sidecar_ok && k1 -n b05-ns rollout status deploy/b05-app --timeout=40s; }
logs_ok() {
  local pod out i
  for i in $(seq 1 10); do
    pod="$(k1 -n b05-ns get pods -l app=b05-app -o json | jq -r '[.items[] | select(.metadata.deletionTimestamp == null)][0].metadata.name')"
    out="$(k1 -n b05-ns logs "$pod" -c log-shipper)"
    grep -q 'prepared by init' <<<"$out" && grep -q 'b05 heartbeat' <<<"$out" && return 0
    sleep 2
  done
  return 1
}

check "1. emptyDir volume logs is mounted at /var/log/app in app" app_mount
check "1. Container app is otherwise unchanged and still the only regular container" app_untouched
check "2. Init container prepare uses the shared volume" init_ok
check "3. log-shipper is a native sidecar on the shared volume" sidecar_ok
check "3. log-shipper starts after prepare" order_ok
check "4. The rollout of b05-app completed" rolled_out
check "4. log-shipper logs show the init line and the app's log" logs_ok
