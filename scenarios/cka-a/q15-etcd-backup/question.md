# Question 15 — etcd Backup & Restore

The control plane of **cluster2** runs a single etcd instance as a static pod.
The `etcdctl` and `etcdutl` binaries (etcd 3.7.0) are already installed at
`/usr/local/bin` on node `cluster2-master1`. All work in this question happens
on that node; use the PKI certificates under `/etc/kubernetes/pki/etcd/` to
talk to etcd.

Note: etcd 3.7 removed the `etcdctl snapshot restore` and
`etcdctl snapshot status` subcommands — use `etcdutl` for those.

1. Create a snapshot of the etcd cluster and save it to
   `/var/lib/backup/q15-snapshot.db` on `cluster2-master1` (create the
   directory if needed).
2. Verify the snapshot is valid by checking its status (hash and revision)
   with `etcdutl`.
3. Restore the snapshot into a brand-new data directory
   `/tmp/q15-restore` on `cluster2-master1` using `etcdutl`. Do not touch the
   live etcd data directory.
