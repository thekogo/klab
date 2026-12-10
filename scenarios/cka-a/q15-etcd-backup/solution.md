# Solution 15 — etcd Backup & Restore

All commands run on node `cluster2-master1` (first: `ssh cluster2-master1`).
The etcd client certificates live under `/etc/kubernetes/pki/etcd/`, and etcd
listens on `https://127.0.0.1:2379` inside the node.

## 1. Take the snapshot

```bash
mkdir -p /var/lib/backup

ETCDCTL_API=3 etcdctl \
  --endpoints=https://127.0.0.1:2379 \
  --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/server.crt \
  --key=/etc/kubernetes/pki/etcd/server.key \
  snapshot save /var/lib/backup/q15-snapshot.db
```

Output ends with `Snapshot saved at /var/lib/backup/q15-snapshot.db`.

## 2. Verify the snapshot

`etcdctl snapshot status` was removed in etcd 3.7 — use `etcdutl`:

```bash
etcdutl snapshot status /var/lib/backup/q15-snapshot.db
# f78f2a97, 1285, 382, 1.7 MB, 3.7.0   (hash, revision, keys, size, version)
```

or with JSON output:

```bash
etcdutl snapshot status /var/lib/backup/q15-snapshot.db -w json
```

## 3. Restore into a new data directory

`etcdctl snapshot restore` was also removed in etcd 3.7 — use `etcdutl`:

```bash
etcdutl snapshot restore /var/lib/backup/q15-snapshot.db \
  --data-dir=/tmp/q15-restore
```

Verify the restore created a complete etcd data directory:

```bash
ls /tmp/q15-restore/member
# snap  wal
```

The restored data dir is *not* wired into the running etcd pod — restoring to
a separate directory is exactly what the task asks for, so the live etcd is
untouched.
