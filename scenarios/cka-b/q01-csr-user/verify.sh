#!/usr/bin/env bash
# q01 verify — checks are numbered after the subtasks in question.md
_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_here/../../../lib/common.sh"

D=/tmp/klab-b01
dana() { kubectl --kubeconfig "$D/dana.kubeconfig" "$@"; }

csr_subject() {
  local s; s="$(openssl req -in $D/dana.csr -noout -verify -subject -nameopt multiline 2>/dev/null)"
  grep -Eq 'commonName += b01-dana$' <<<"$s" && grep -Eq 'organizationName += b01-devs$' <<<"$s"
}
csr_matches_key() {
  local k; k="$(openssl pkey -in $D/dana.key -pubout)" && [ -n "$k" ] && [ "$k" = "$(openssl req -in $D/dana.csr -noout -pubkey)" ]
}
csr_object() {
  k1 get csr b01-dana -o json | jq -e '.spec.signerName == "kubernetes.io/kube-apiserver-client"
    and .spec.expirationSeconds == 86400
    and any(.status.conditions[]?; .type == "Approved")'
}
cert_saved() {
  local c; c="$(openssl x509 -in $D/dana.crt -outform DER | sha256sum)"
  [ -s $D/dana.crt ] && [ "$c" = "$(k1 get csr b01-dana -o jsonpath='{.status.certificate}' | base64 -d | openssl x509 -outform DER | sha256sum)" ] \
    && [ "$(openssl x509 -in $D/dana.crt -noout -pubkey)" = "$(openssl pkey -in $D/dana.key -pubout)" ]
}
role_ok() {
  local v
  for v in get list watch; do k1 -n b01-ns auth can-i $v pods --as=x --as-group=b01-devs || return 1; done
  k1 -n b01-ns auth can-i get pods --subresource=log --as=x --as-group=b01-devs || return 1
  k1 -n b01-ns get role b01-dev-role || return 1
  ! k1 -n b01-ns auth can-i delete pods --as=x --as-group=b01-devs
}
binding_ok() {
  k1 -n b01-ns get rolebinding b01-dev-rb -o json | jq -e '.roleRef.kind == "Role" and .roleRef.name == "b01-dev-role"
    and any(.subjects[]; .kind == "Group" and .name == "b01-devs")'
}
kubeconfig_ok() {
  [ "$(dana config view --minify -o jsonpath='{..namespace}')" = b01-ns ] \
    && [ "$(dana auth whoami -o jsonpath='{.status.userInfo.username}')" = b01-dana ] \
    && dana get pods -o name | grep -qx pod/b01-web
}
secrets_forbidden() { dana get pods && dana get secrets 2>&1 | grep -q Forbidden; }

check "1. CSR file is for user b01-dana in group b01-devs" csr_subject
check "1. dana.key matches dana.csr" csr_matches_key
check "2. CertificateSigningRequest b01-dana: right signer, 24h, approved" csr_object
check "2. Issued certificate saved to dana.crt and matches the key" cert_saved
check "3. Role b01-dev-role grants exactly the needed pod access" role_ok
check "3. RoleBinding b01-dev-rb binds the role to group b01-devs" binding_ok
check "4. dana.kubeconfig logs in as b01-dana and lists pods in b01-ns" kubeconfig_ok
check "4. Listing secrets with dana.kubeconfig is forbidden" secrets_forbidden
