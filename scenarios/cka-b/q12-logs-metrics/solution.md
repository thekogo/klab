# Solution 12 — Logs, Metrics and a Broken Rollout

All commands against **cluster1**.

## 1. Logs of a pod with several containers

`--prefix` shows which container a line comes from.

```bash
kubectl config use-context cluster1
kubectl -n b12-ns logs b12-checkout --all-containers --prefix | grep ERROR
kubectl -n b12-ns logs b12-checkout -c payment | grep ERROR > /tmp/klab-b12/errors.log
```

## 2. Log of the previous container instance

```bash
kubectl -n b12-ns get pod b12-flaky        # RESTARTS 1
kubectl -n b12-ns logs b12-flaky --previous > /tmp/klab-b12/crash.log
cat /tmp/klab-b12/crash.log
```

## 3. Highest CPU usage

This needs metrics-server, which `klab up` installs (but not `klab up --fast`).

```bash
kubectl -n b12-ns top pod -l app=b12-worker --sort-by=cpu
kubectl -n b12-ns top pod -l app=b12-worker --sort-by=cpu --no-headers \
  | head -1 | awk '{print $1}' > /tmp/klab-b12/top-cpu.txt
```

## 4. Two faults in one deployment

```bash
kubectl -n b12-ns get pods -l app=b12-orders      # ImagePullBackOff
kubectl -n b12-ns describe pods -l app=b12-orders | tail -5
kubectl -n b12-ns set image deploy/b12-orders orders=nginx:1.29-alpine
sleep 5
kubectl -n b12-ns get pods -l app=b12-orders      # now CreateContainerConfigError
kubectl -n b12-ns describe pods -l app=b12-orders | grep -i "couldn't find key" || true
kubectl -n b12-ns get cm b12-orders-config -o yaml   # the key is DB_HOST
```

The second fault only shows up after the image can be pulled. Always check the
pods again after a fix. Correct the key with `kubectl edit`, or:

```bash
kubectl -n b12-ns patch deploy b12-orders --type=json -p \
  '[{"op":"replace","path":"/spec/template/spec/containers/0/env/0/valueFrom/configMapKeyRef/key","value":"DB_HOST"}]'
kubectl -n b12-ns rollout status deploy/b12-orders
```
