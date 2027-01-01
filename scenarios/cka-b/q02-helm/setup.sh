#!/usr/bin/env bash
# q02 setup — local chart plus a release whose last upgrade is broken (idempotent)
_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_here/../../../lib/common.sh"

command -v helm >/dev/null || { echo "helm is not installed on this machine (needed for q02)" >&2; exit 1; }
h() { helm --kube-context "$CTX1" -n b02-ns "$@"; }

rm -rf /tmp/klab-b02
mkdir -p /tmp/klab-b02
cp -r "$_here/chart" /tmp/klab-b02/webapp

recreate_ns k1 b02-ns
h install b02-api /tmp/klab-b02/webapp --wait --timeout 120s >/dev/null
# revision 2: image tag that does not exist
h upgrade b02-api /tmp/klab-b02/webapp --set image.tag=1.29-alpnie >/dev/null
