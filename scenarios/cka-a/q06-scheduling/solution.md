# Solution 6 — Pin Workloads to a Tainted Worker

All commands against **cluster1**.

## 1. Create the deployment

```bash
kubectl create deployment q06-deploy -n q06-ns \
  --image=nginx:1.29-alpine --replicas=3
```

## 2. Taint toleration + node selector

`kubectl create deployment` does not support tolerations or node selectors, so
generate YAML and edit, or patch in one go:

```bash
kubectl -n q06-ns patch deployment q06-deploy --type=json -p '[
  {"op":"add","path":"/spec/template/spec/tolerations",
   "value":[{"key":"q06-role","operator":"Exists","effect":"NoSchedule"}]},
  {"op":"add","path":"/spec/template/spec/nodeSelector",
   "value":{"kubernetes.io/hostname":"cluster1-worker"}}
]'
```

Notes:
- Without the toleration the pods stay `Pending` because the taint
  `q06-role=worker:NoSchedule` repels them from `cluster1-worker`.
- `operator: Exists` matches the taint regardless of its value; using
  `operator: Equal` with `value: worker` is equally correct.

## 3. Resource requests and limits

```bash
kubectl -n q06-ns set resources deployment q06-deploy \
  --requests=cpu=50m,memory=64Mi \
  --limits=cpu=100m,memory=128Mi
```

## Verify

```bash
kubectl -n q06-ns get pods -l app=q06-deploy -o wide
# all 3 pods RUNNING, NODE = cluster1-worker

kubectl -n q06-ns get deploy q06-deploy \
  -o jsonpath='{.spec.template.spec.tolerations}{"\n"}{.spec.template.spec.nodeSelector}{"\n"}{.spec.template.spec.containers[0].resources}'
```
