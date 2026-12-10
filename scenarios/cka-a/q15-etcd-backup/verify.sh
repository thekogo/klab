#!/usr/bin/env bash
# q15 verify — one check per numbered subtask in question.md
_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_here/../../../lib/common.sh"

# 1. snapshot exists and is non-empty
check "1. Snapshot /var/lib/backup/q15-snapshot.db exists and is non-empty" \
  ksshx cluster2-master1 test -s /var/lib/backup/q15-snapshot.db

# 2. snapshot is a valid etcd snapshot (status reports hash and revision)
check "2. Snapshot status via etcdutl reports a hash" \
  ksshx cluster2-master1 sh -c 'etcdutl snapshot status /var/lib/backup/q15-snapshot.db -w json 2>/dev/null | grep -q "\"hash\""'
check "2. Snapshot status via etcdutl reports a revision" \
  ksshx cluster2-master1 sh -c 'etcdutl snapshot status /var/lib/backup/q15-snapshot.db -w json 2>/dev/null | grep -q "\"revision\""'

# 3. restored into a NEW data dir
check "3. Restored data dir /tmp/q15-restore contains member/" \
  ksshx cluster2-master1 test -d /tmp/q15-restore/member
check "3. Restored data dir holds the restored bolt db" \
  ksshx cluster2-master1 test -s /tmp/q15-restore/member/snap/db
