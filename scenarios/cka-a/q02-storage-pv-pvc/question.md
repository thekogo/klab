# Question 2 — Serve Static Content from a Node

The web team wants to serve a static site on **cluster1**. The site content is
already staged on node `cluster1-worker` at `/tmp/q02-data` (it contains an
`index.html`). Your job is to expose that directory as Kubernetes storage and
serve it with nginx.

All resources in this question use the namespace `q02-ns` (already created) and
`cluster1` unless stated differently.

1. Create a PersistentVolume `q02-pv` with capacity `1Gi`, access mode
   `ReadWriteOnce` and reclaim policy `Retain`, backed by a hostPath volume at
   `/tmp/q02-data`.
2. Create a PersistentVolumeClaim `q02-pvc` in namespace `q02-ns` requesting
   `500Mi` with access mode `ReadWriteOnce`. It must bind to `q02-pv`.
3. Create a pod `q02-pod` in namespace `q02-ns` using image `nginx:1.29-alpine`
   that mounts `q02-pvc` at `/usr/share/nginx/html`. The pod must run on node
   `cluster1-worker` (so it can access the hostPath) and must serve the staged
   `index.html`.
