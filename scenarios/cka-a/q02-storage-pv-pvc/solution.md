# Solution 2 — Serve Static Content from a Node

All commands against `cluster1`.

## 1. PersistentVolume (hostPath on the worker)

hostPath PVs are node-agnostic from the API's point of view — the path only
exists on `cluster1-worker`, so the pod must later be pinned there.

```bash
kubectl apply -f - <<'EOF'
apiVersion: v1
kind: PersistentVolume
metadata:
  name: q02-pv
spec:
  capacity:
    storage: 1Gi
  accessModes:
    - ReadWriteOnce
  persistentVolumeReclaimPolicy: Retain
  hostPath:
    path: /tmp/q02-data
EOF
```

## 2. PersistentVolumeClaim

The PV has no StorageClass, so the claim must set `storageClassName: ""` (or
name the PV explicitly) to avoid binding to the default `standard` class:

```bash
kubectl apply -n q02-ns -f - <<'EOF'
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: q02-pvc
spec:
  storageClassName: ""
  volumeName: q02-pv
  accessModes:
    - ReadWriteOnce
  resources:
    requests:
      storage: 500Mi
EOF
```

(`volumeName: q02-pv` pins the binding; alternatively `spec.selector` with a
PV label. A plain 500Mi/RWO claim with empty class would also bind to q02-pv
because it is the only non-class PV that fits.)

Check binding:

```bash
kubectl -n q02-ns get pvc q02-pvc     # STATUS = Bound
```

## 3. Pod consuming the claim

The pod must be scheduled on `cluster1-worker` or it cannot see the hostPath:

```bash
kubectl apply -n q02-ns -f - <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: q02-pod
spec:
  nodeName: cluster1-worker
  containers:
    - name: web
      image: nginx:1.29-alpine
      volumeMounts:
        - name: data
          mountPath: /usr/share/nginx/html
  volumes:
    - name: data
      persistentVolumeClaim:
        claimName: q02-pvc
EOF
```

Verify end to end:

```bash
kubectl -n q02-ns get pod q02-pod -o wide   # NODE = cluster1-worker, Running
kubectl -n q02-ns exec q02-pod -- wget -qO- http://localhost
# q02-storage-ok
```
