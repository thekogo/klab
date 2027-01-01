# Solution 9 — StatefulSet with Persistent Storage

All commands against **cluster1**.

## 1–2. Service and StatefulSet

```bash
kubectl config use-context cluster1
kubectl apply -f - <<'YAML'
apiVersion: v1
kind: Service
metadata:
  name: b09-db
  namespace: b09-ns
spec:
  clusterIP: None
  selector:
    app: b09-db
  ports:
  - port: 80
---
apiVersion: apps/v1
kind: StatefulSet
metadata:
  name: b09-db
  namespace: b09-ns
spec:
  serviceName: b09-db
  replicas: 3
  selector:
    matchLabels:
      app: b09-db
  template:
    metadata:
      labels:
        app: b09-db
    spec:
      containers:
      - name: db
        image: nginx:1.29-alpine
        ports:
        - containerPort: 80
        volumeMounts:
        - name: data
          mountPath: /data
  volumeClaimTemplates:
  - metadata:
      name: data
    spec:
      storageClassName: standard
      accessModes: ["ReadWriteOnce"]
      resources:
        requests:
          storage: 100Mi
YAML
kubectl -n b09-ns rollout status sts/b09-db
kubectl -n b09-ns get pvc      # data-b09-db-0, data-b09-db-1, data-b09-db-2
```

## 3. Data survives the pod

The replacement pod has the same name and therefore gets the same PVC.

```bash
kubectl -n b09-ns exec b09-db-1 -- sh -c 'echo keep-me > /data/marker'
kubectl -n b09-ns delete pod b09-db-1
sleep 3
kubectl -n b09-ns wait --for=condition=Ready pod/b09-db-1 --timeout=90s
kubectl -n b09-ns exec b09-db-1 -- cat /data/marker
```

## 4. PVC retention policy

By default PVCs stay behind after a scale-down. Set the policy **before**
scaling.

```bash
kubectl -n b09-ns patch sts b09-db -p \
  '{"spec":{"persistentVolumeClaimRetentionPolicy":{"whenScaled":"Delete","whenDeleted":"Retain"}}}'
sleep 3
kubectl -n b09-ns scale sts b09-db --replicas=2
kubectl -n b09-ns wait --for=delete pvc/data-b09-db-2 --timeout=90s
kubectl -n b09-ns get pods,pvc
```
