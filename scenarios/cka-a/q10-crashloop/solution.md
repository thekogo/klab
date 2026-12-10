# Solution 10 — Pods Keep Crashing

All commands against `cluster1`, namespace `q10-ns`.

## 1. Diagnose, then fix the command in place

```bash
kubectl -n q10-ns get pods
# pods of q10-deploy in CrashLoopBackOff / Error

kubectl -n q10-ns logs deploy/q10-deploy --previous
# or: kubectl -n q10-ns logs <pod> --previous
# sh: line 1: sleeo: not found     <- a typo in the container command

kubectl -n q10-ns describe pod -l app=q10-app | grep -A5 Events
# Back-off restarting failed container
```

The container command contains a typo: `sleeo 3600` instead of `sleep 3600`.
Fix the deployment in place (do NOT delete it):

```bash
kubectl -n q10-ns edit deployment q10-deploy
# change: - ["sh", "-c", "sleeo 3600"]
# to:     - ["sh", "-c", "sleep 3600"]
```

Equivalent one-liner with a patch:

```bash
kubectl -n q10-ns patch deployment q10-deploy --type=json \
  -p='[{"op":"replace","path":"/spec/template/spec/containers/0/command/2","value":"sleep 3600"}]'
```

## 2. Pods Running

```bash
kubectl -n q10-ns get pods -l app=q10-app
# NAME                         READY   STATUS    RESTARTS   AGE
# q10-deploy-<hash>-<id>       1/1     Running   0          30s
```

## 3. Rollout complete

```bash
kubectl -n q10-ns rollout status deployment/q10-deploy
# deployment "q10-deploy" successfully rolled out
```
