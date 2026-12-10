# Solution 7 — Horizontal Pod Autoscaler

All commands against **cluster1**.

## 1. Add the missing cpu request

An HPA on CPU utilization refuses to work when the pods have no CPU request —
there is nothing to compute a percentage against.

```bash
kubectl -n q07-ns set resources deployment q07-deploy --requests=cpu=100m
```

## 2. Create the HPA

Imperative one-liner (fastest in the exam):

```bash
kubectl -n q07-ns autoscale deployment q07-deploy \
  --name=q07-hpa --min=2 --max=5 --cpu-percent=40
```

Equivalent manifest (autoscaling/v2):

```yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: q07-hpa
  namespace: q07-ns
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: q07-deploy
  minReplicas: 2
  maxReplicas: 5
  metrics:
    - type: Resource
      resource:
        name: cpu
        target:
          type: Utilization
          averageUtilization: 40
```

## 3. Confirm it works

It takes up to a minute for the HPA to collect the first metrics:

```bash
kubectl -n q07-ns get hpa q07-hpa
kubectl -n q07-ns describe hpa q07-hpa
```

Expected in `describe` output:

```
Conditions:
  Type            Status  Reason
  AbleToScale     True    ReadyForNewScale
  ScalingActive   True    ValidMetricFound   (the HPA was able to successfully
                                               calculate a replica count ...)
Metrics:  ( current / target )
  resource cpu on pods:  0% (1) / 40%
```

If you see `ScalingActive False / FailedGetResourceMetric` or `<unknown>`, the
cpu request from step 1 is missing (re-check with
`kubectl -n q07-ns get deploy q07-deploy -o jsonpath='{.spec.template.spec.containers[0].resources}'`).
