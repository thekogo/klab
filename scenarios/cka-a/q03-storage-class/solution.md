# Solution 3 — Dynamic Provisioning with a Custom StorageClass

All commands against `cluster1`.

## 1. StorageClass

```bash
kubectl apply -f - <<'EOF'
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: q03-local
provisioner: rancher.io/local-path
reclaimPolicy: Retain
volumeBindingMode: WaitForFirstConsumer
EOF
```

`WaitForFirstConsumer` means the PV is only provisioned once a pod actually
uses the claim. Do NOT add the annotation
`storageclass.kubernetes.io/is-default-class: "true"` — the question requires
it not to be the default. Confirm:

```bash
kubectl get sc    # q03-local listed, no (default) marker
```

## 2. PersistentVolumeClaim

```bash
kubectl apply -n q03-ns -f - <<'EOF'
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: q03-pvc
spec:
  storageClassName: q03-local
  accessModes:
    - ReadWriteOnce
  resources:
    requests:
      storage: 100Mi
EOF
```

With `WaitForFirstConsumer` the claim stays `Pending` until step 3 — that is
expected, not an error.

## 3. Pod consuming the claim

```bash
kubectl apply -n q03-ns -f - <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: q03-pod
spec:
  containers:
    - name: web
      image: nginx:1.27-alpine
      volumeMounts:
        - name: data
          mountPath: /usr/share/nginx/html
  volumes:
    - name: data
      persistentVolumeClaim:
        claimName: q03-pvc
EOF
```

Verify:

```bash
kubectl -n q03-ns get pvc q03-pvc   # STATUS = Bound
kubectl -n q03-ns get pod q03-pod   # STATUS = Running
kubectl get pv                      # PV for q03-pvc, reclaim policy as recorded
```

Note: the `standard` StorageClass in this cluster uses the same local-path
provisioner; provisioning works the same way, just bound to `q03-local`.
