# Solution 10 — Recover Data from a Released Volume

All commands against **cluster1**.

## 1. Make the PV available again

```bash
kubectl config use-context cluster1
kubectl get pv b10-pv          # STATUS Released, CLAIM b10-ns/b10-orders-data
```

A `Released` PV still points to its old claim, including that claim's UID, so no
new PVC can bind to it. Remove the reference (or delete `spec.claimRef` with
`kubectl edit pv b10-pv`):

```bash
kubectl patch pv b10-pv --type=json -p '[{"op":"remove","path":"/spec/claimRef"}]'
kubectl get pv b10-pv          # STATUS Available
```

## 2. PVC

The storage class of the PVC must equal the one of the PV. Without
`storageClassName`, the default class would provision a new empty volume.
`volumeName` pins the claim to this PV.

```bash
kubectl apply -f - <<'YAML'
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: b10-data
  namespace: b10-ns
spec:
  storageClassName: b10-manual
  volumeName: b10-pv
  accessModes: ["ReadWriteOnce"]
  resources:
    requests:
      storage: 200Mi
YAML
kubectl -n b10-ns get pvc b10-data
```

## 3. Bring the app back

```bash
sed -i 's/claimName: ""/claimName: b10-data/' /tmp/klab-b10/orders.yaml
kubectl apply -f /tmp/klab-b10/orders.yaml
kubectl -n b10-ns rollout status deploy/b10-orders
kubectl -n b10-ns exec deploy/b10-orders -- cat /data/orders.txt
```

## 4. Protect the other volume

The reclaim policy is a property of the PV, not of the PVC. Dynamically
provisioned PVs inherit it from their StorageClass, usually `Delete`.

```bash
PV=$(kubectl -n b10-ns get pvc b10-scratch -o jsonpath='{.spec.volumeName}')
kubectl patch pv "$PV" -p '{"spec":{"persistentVolumeReclaimPolicy":"Retain"}}'
kubectl get pv
```
