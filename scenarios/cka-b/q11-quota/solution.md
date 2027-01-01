# Solution 11 — Deployment Without Pods

All commands against **cluster1**.

## 1. Find the reason

There is no pod to describe, so look one level up. The ReplicaSet creates the
pods, and its events contain the error.

```bash
kubectl config use-context cluster1
kubectl -n b11-ns get deploy,rs,pods
kubectl -n b11-ns describe rs
kubectl -n b11-ns get events --field-selector reason=FailedCreate \
  -o jsonpath='{.items[0].message}' > /tmp/klab-b11/reason.txt
cat /tmp/klab-b11/reason.txt
# ... forbidden: failed quota: b11-quota: must specify limits.cpu ...
```

As soon as a quota covers requests or limits, every new container in the
namespace must set them.

## 2. Fix the deployment

```bash
kubectl -n b11-ns set resources deploy b11-app \
  --requests=cpu=100m,memory=64Mi --limits=cpu=200m,memory=128Mi
kubectl -n b11-ns rollout status deploy/b11-app
kubectl -n b11-ns describe quota b11-quota
```

## 3. LimitRange

`default` is the default **limit**; `defaultRequest` is the default request.

```bash
kubectl apply -f - <<'YAML'
apiVersion: v1
kind: LimitRange
metadata:
  name: b11-limits
  namespace: b11-ns
spec:
  limits:
  - type: Container
    defaultRequest:
      cpu: 50m
      memory: 32Mi
    default:
      cpu: 100m
      memory: 64Mi
YAML
```

## 4. Proof

Defaults are added when a pod is created; existing pods do not change.

```bash
kubectl -n b11-ns run b11-probe --image=nginx:1.29-alpine
kubectl -n b11-ns wait --for=condition=Ready pod/b11-probe --timeout=60s
kubectl -n b11-ns get pod b11-probe -o jsonpath='{.spec.containers[0].resources}'
```
