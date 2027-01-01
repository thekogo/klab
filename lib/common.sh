#!/usr/bin/env bash
# Shared library for klab scenario setup/verify scripts and the CLI.

KLAB_HOME="${KLAB_HOME:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
STATE_DIR="$KLAB_HOME/.state"
KUBECONFIG_KLAB="$STATE_DIR/klab.kubeconfig"
export KUBECONFIG="$KUBECONFIG_KLAB"

export CTX1="cluster1"
export CTX2="cluster2"

# kubectl shortcuts (exam-style context names)
k1() { kubectl --context "$CTX1" "$@"; }
k2() { kubectl --context "$CTX2" "$@"; }

# Node alias -> docker container name (kind names nodes <cluster>-control-plane / <cluster>-worker)
node_container() {
  case "$1" in
    cluster1-master1|cluster1-control-plane) echo cluster1-control-plane ;;
    cluster1-worker1|cluster1-worker)        echo cluster1-worker ;;
    cluster1-worker2)                        echo cluster1-worker2 ;;
    cluster2-master1|cluster2-control-plane) echo cluster2-control-plane ;;
    sandbox-master1|sandbox-control-plane)   echo sandbox-control-plane ;;
    sandbox-worker1|sandbox-worker)          echo sandbox-worker ;;
    sandbox-worker2)                         echo sandbox-worker2 ;;
    *) echo "" ;;
  esac
}

# ssh-like access into a node, mimicking exam `ssh cluster1-master1`
kssh() {
  local c; c="$(node_container "$1")"
  if [ -z "$c" ]; then echo "unknown node: $1 (try cluster1-master1, cluster1-worker1, cluster2-master1, sandbox-master1, sandbox-worker1, sandbox-worker2)" >&2; return 1; fi
  shift
  if [ $# -eq 0 ]; then docker exec -it "$c" bash -l; else docker exec -it "$c" "$@"; fi
}
# non-interactive variant for scripts
ksshx() {
  local c; c="$(node_container "$1")"
  [ -z "$c" ] && return 1
  shift
  docker exec "$c" "$@"
}
# make helpers usable inside `bash -c` checks in verify scripts
export -f k1 k2 ksshx node_container 2>/dev/null || true

# recreate_ns <k1|k2> <namespace> — delete the namespace, wait until it is gone, create it empty
recreate_ns() {
  local k="$1" ns="$2" _i
  "$k" delete ns "$ns" --ignore-not-found --wait=false >/dev/null 2>&1
  for _i in $(seq 1 90); do "$k" get ns "$ns" >/dev/null 2>&1 || break; sleep 2; done
  "$k" create ns "$ns" >/dev/null
}

# ---- verification helpers (used by scenario verify.sh) ----
_CHECK_N=0
_emit() { # _emit PASS|FAIL desc
  _CHECK_N=$((_CHECK_N+1))
  local tag="${QID:-q??}"
  echo "$1 $tag-$_CHECK_N|$2"
}

# check "<description>" <test command...>  — passes if command exits 0
check() {
  local desc="$1"; shift
  if "$@" >/dev/null 2>&1; then _emit PASS "$desc"; else _emit FAIL "$desc"; fi
}

_trim() { sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//'; }

# check_eq "<desc>" <expected> <cmd...> — trimmed stdout equals expected
check_eq() {
  local desc="$1" expected="$2"; shift 2
  local out; out="$("$@" 2>/dev/null | _trim)"
  if [ "$out" = "$expected" ]; then _emit PASS "$desc"; else _emit FAIL "$desc"; fi
}

# check_contains "<desc>" <substring> <cmd...> — stdout contains substring
check_contains() {
  local desc="$1" needle="$2"; shift 2
  local out; out="$("$@" 2>/dev/null)"
  case "$out" in *"$needle"*) _emit PASS "$desc";; *) _emit FAIL "$desc";; esac
}

# check_json "<desc>" <resource-args...> <jq-expr> is intentionally NOT provided;
# use: check "..." bash -c '...' k_get ... if a complex assertion is needed.
