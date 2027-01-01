#!/usr/bin/env bash
# q09 setup — empty namespace (idempotent)
_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_here/../../../lib/common.sh"

recreate_ns k1 b09-ns
