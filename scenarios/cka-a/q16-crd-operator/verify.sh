#!/usr/bin/env bash
# q16 verify — one check per numbered subtask in question.md
_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_here/../../../lib/common.sh"
NS=q16-ns

# 1. CRD exists, correct structure, Established
check "1. CRD widgets.q16.example.com exists" \
  k1 get crd widgets.q16.example.com
check "1. CRD is Established" \
  bash -c 'k1 get crd widgets.q16.example.com -o json | jq -e '\''any(.status.conditions[]; .type=="Established" and .status=="True")'\'''
check "1. CRD serves v1alpha1 Widget, namespaced, with size+power spec" \
  bash -c 'k1 get crd widgets.q16.example.com -o json | jq -e '\''(.spec.scope=="Namespaced") and (.spec.group=="q16.example.com") and (.spec.names.kind=="Widget") and (.spec.names.plural=="widgets") and (.spec.names.singular=="widget") and ((.spec.names.shortNames // []) | index("wg") != null) and any(.spec.versions[]; .name=="v1alpha1" and (.schema.openAPIV3Schema.properties.spec.required | index("size") != null) and .schema.openAPIV3Schema.properties.spec.properties.size.type=="string" and .schema.openAPIV3Schema.properties.spec.properties.power.type=="integer")'\'''

# 2. Widgets with exact spec values
check "2. Widget q16-small has size S / power 10" \
  bash -c 'k1 -n q16-ns get widget q16-small -o json | jq -e '\''(.spec.size=="S") and (.spec.power==10)'\'''
check "2. Widget q16-large has size XL / power 100" \
  bash -c 'k1 -n q16-ns get widget q16-large -o json | jq -e '\''(.spec.size=="XL") and (.spec.power==100)'\'''

# 3. Operator deployment with SA and label, available
check "3. Deployment q16-operator is Available with 1 replica" \
  bash -c 'k1 -n q16-ns get deploy q16-operator -o json | jq -e '\''(.status.conditions[] | select(.type=="Available") | .status) == "True" and .spec.replicas==1'\'''
check "3. Deployment q16-operator uses image busybox:1.36 and the sleep command" \
  bash -c 'k1 -n q16-ns get deploy q16-operator -o json | jq -e '\''(.spec.template.spec.containers[0].image=="busybox:1.36") and (.spec.template.spec.containers[0].command | join(" ") | test("sleep"))'\'''
check "3. Deployment q16-operator uses SA q16-operator-sa and label app=q16-operator" \
  bash -c 'k1 -n q16-ns get deploy q16-operator -o json | jq -e '\''(.spec.template.spec.serviceAccountName=="q16-operator-sa") and (.spec.template.metadata.labels.app=="q16-operator")'\'''
check "3. SA q16-operator-sa exists in q16-ns" \
  k1 -n "$NS" get serviceaccount q16-operator-sa
