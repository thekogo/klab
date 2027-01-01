# Solution 6 — DaemonSet and Pod Priority

All commands against **cluster1**.

## 1–2. DaemonSet

`kubectl create` has no DaemonSet generator. Create a deployment with
`--dry-run=client -o yaml`, change the kind and drop `replicas`, `strategy` and
`status`, or copy the example from the docs.

A toleration with only `operator: Exists` matches every taint.

```bash
kubectl config use-context cluster1
kubectl apply -f - <<'YAML'
apiVersion: apps/v1
kind: DaemonSet
metadata:
  name: b06-agent
  namespace: b06-ns
spec:
  selector:
    matchLabels:
      app: b06-agent
  updateStrategy:
    type: RollingUpdate
    rollingUpdate:
      maxUnavailable: 2
  template:
    metadata:
      labels:
        app: b06-agent
    spec:
      tolerations:
      - operator: Exists
      containers:
      - name: agent
        image: busybox:1.36
        command: ["sleep", "infinity"]
        resources:
          requests:
            cpu: 10m
            memory: 16Mi
YAML
kubectl -n b06-ns rollout status ds/b06-agent
kubectl -n b06-ns get pods -o wide     # one pod per node
```

## 3. PriorityClass

```bash
kubectl get priorityclass              # b06-platform: 730000
kubectl create priorityclass b06-high --value=729999 --description="important APIs"
```

## 4. Use it in the deployment

Priority is resolved when a pod is created, so changing the template triggers
the new rollout you need.

```bash
kubectl -n b06-ns patch deploy b06-api \
  -p '{"spec":{"template":{"spec":{"priorityClassName":"b06-high"}}}}'
kubectl -n b06-ns rollout status deploy/b06-api
kubectl -n b06-ns get pods -o custom-columns=NAME:.metadata.name,PRIORITY:.spec.priority
```
