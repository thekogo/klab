# Question 11 — Pod Stuck in Pending

A teammate created a pod `q11-pod` in namespace `q11-ns` on **cluster1** that
mounts the claim `q11-pvc`. The pod has been stuck in `Pending` for an hour and
the website it serves is down. The storage team confirmed they will **not**
provision anything dynamically — you must supply the volume yourself.

Work in namespace `q11-ns` on `cluster1`. The directory `/tmp/q11-data`
already exists on node `cluster1-worker`.

1. Create a PersistentVolume `q11-pv` with capacity `99Gi`, access mode
   `ReadWriteOnce`, backed by a `hostPath` volume at `/tmp/q11-data` on
   `cluster1-worker`, so that it can satisfy `q11-pvc`.
2. Confirm the PersistentVolumeClaim `q11-pvc` is `Bound` to your volume.
3. Confirm the pod `q11-pod` is `Running`.
