# Solution 11 — Pod Stuck in Pending

All commands against `cluster1`, namespace `q11-ns`.

## 1. Diagnose, then create the missing PV

```bash
kubectl -n q11-ns get pod q11-pod
# STATUS: Pending

kubectl -n q11-ns describe pod q11-pod
# Events:
#   Warning  FailedScheduling ... persistentvolume-controller:
#   waiting for a volume to be created, either by external provisioner
#   or once "q11-pv" ...

kubectl -n q11-ns get pvc q11-pvc
# STATUS: Pending   (99Gi, RWO, storageClassName "" -> needs a manual PV)
```

No PV matching 99Gi/RWO exists, so create one pointing at the prepared
directory on the worker:

```bash
kubectl apply -f - <<'EOF'
apiVersion: v1
kind: PersistentVolume
metadata:
  name: q11-pv
spec:
  capacity:
    storage: 99Gi
  accessModes:
  - ReadWriteOnce
  persistentVolumeReclaimPolicy: Retain
  storageClassName: ""
  hostPath:
    path: /tmp/q11-data
  nodeAffinity:
    required:
      nodeSelectorTerms:
      - matchExpressions:
        - key: kubernetes.io/hostname
          operator: In
          values:
          - cluster1-worker
EOF
```

(The `nodeAffinity` pins the PV to `cluster1-worker`; the PVC already binds
because the pod is pinned to that node, but it makes the intent explicit.)

## 2. PVC Bound

```bash
kubectl -n q11-ns get pvc q11-pvc
# NAME      STATUS   VOLUME   CAPACITY   ACCESS MODES
# q11-pvc   Bound    q11-pv   99Gi       RWO
```

## 3. Pod Running

Once the claim binds, the scheduler places the pod:

```bash
kubectl -n q11-ns get pod q11-pod
# NAME      READY   STATUS    RESTARTS   AGE
# q11-pod   1/1     Running   0          ...
```
