#!/usr/bin/env bash
# q01 verify — one check per numbered subtask in question.md
_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_here/../../../lib/common.sh"
NS=project-jupiter

check "1. ServiceAccount jupiter-sa exists in $NS" \
  k1 -n "$NS" get serviceaccount jupiter-sa

# Role: full perms on pods, services, deployments (core + apps groups)
check "2. Role jupiter-role grants '*' on pods" \
  bash -c 'k1 -n project-jupiter get role jupiter-role -o json | jq -e '\''(.rules[] | select(.resources | index("pods")) | .verbs | index("*")) != null'\'''
check "2. Role jupiter-role grants '*' on services" \
  bash -c 'k1 -n project-jupiter get role jupiter-role -o json | jq -e '\''(.rules[] | select(.resources | index("services")) | .verbs | index("*")) != null'\'''
check "2. Role jupiter-role grants '*' on deployments" \
  bash -c 'k1 -n project-jupiter get role jupiter-role -o json | jq -e '\''(.rules[] | select(.resources | index("deployments")) | .verbs | index("*")) != null'\'''

check "3. RoleBinding jupiter-rb binds jupiter-sa to jupiter-role" \
  bash -c 'k1 -n project-jupiter get rolebinding jupiter-rb -o json | jq -e '\''(.roleRef.name == "jupiter-role") and (.subjects[] | select(.kind=="ServiceAccount" and .name=="jupiter-sa" and .namespace=="project-jupiter"))'\'''

check "4. ClusterRole jupiter-pv-cr allows list on persistentvolumes" \
  bash -c 'k1 get clusterrole jupiter-pv-cr -o json | jq -e '\''(.rules[] | select(.resources | index("persistentvolumes")) | .verbs | index("list")) != null'\'''
check "4. ClusterRoleBinding jupiter-pv-crb binds jupiter-sa to jupiter-pv-cr" \
  bash -c 'k1 get clusterrolebinding jupiter-pv-crb -o json | jq -e '\''(.roleRef.name == "jupiter-pv-cr") and (.subjects[] | select(.kind=="ServiceAccount" and .name=="jupiter-sa" and .namespace=="project-jupiter"))'\'''

check "5. Pod jupiter-pod running with image nginx:1.29-alpine" \
  bash -c 'k1 -n project-jupiter get pod jupiter-pod -o json | jq -e '\''(.status.phase == "Running") and (.spec.containers[0].image == "nginx:1.29-alpine")'\'''
check "5. Pod jupiter-pod uses serviceAccountName jupiter-sa" \
  bash -c 'k1 -n project-jupiter get pod jupiter-pod -o jsonpath="{.spec.serviceAccountName}" | grep -qx jupiter-sa'
# functional proof the RBAC works end to end
check "5. jupiter-sa can list PVs cluster-wide (impersonation)" \
  k1 --as=system:serviceaccount:project-jupiter:jupiter-sa get pv
