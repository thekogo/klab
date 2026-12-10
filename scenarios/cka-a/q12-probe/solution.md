# Solution 12 — Pod Keeps Restarting

All commands against `cluster1`, namespace `q12-ns`.

## 1. Diagnose the restart loop and fix the probe

```bash
kubectl -n q12-ns get pod q12-pod
# STATUS Running but RESTARTS climbing

kubectl -n q12-ns describe pod q12-pod
# Events:
#   Warning  Unhealthy  ... Liveness probe failed: Get
#   "http://<ip>:81/": dial tcp <ip>:81: connect: connection refused
#   Normal   Killing    ... Container web failed liveness probe, will be restarted

kubectl -n q12-ns get pod q12-pod -o jsonpath='{.spec.containers[0].livenessProbe}'
# {"httpGet":{"path":"/","port":81}, ...}   <- wrong port, nginx listens on 80
```

Container probe fields are not mutable on a running pod, so fix the manifest
and recreate the pod (keep the same name):

```bash
kubectl -n q12-ns get pod q12-pod -o yaml > /tmp/q12-pod.yaml
vim /tmp/q12-pod.yaml            # port: 81  ->  port: 80
kubectl -n q12-ns delete pod q12-pod
kubectl apply -f /tmp/q12-pod.yaml
```

## 2. Restarts stopped

```bash
watch kubectl -n q12-ns get pod q12-pod
# RESTARTS stays at 0, no more Unhealthy/Killing events
kubectl -n q12-ns describe pod q12-pod | grep -i unhealthy
# (no new entries)
```

## 3. Pod Running

```bash
kubectl -n q12-ns get pod q12-pod
# NAME      READY   STATUS    RESTARTS   AGE
# q12-pod   1/1     Running   0          1m
```
