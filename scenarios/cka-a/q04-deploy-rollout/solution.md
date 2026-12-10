# Solution 4 — Rollout Management Under Pressure

All commands against `cluster1`, namespace `q04-ns`. The setup already created
the deployment at 3 replicas of `nginx:1.27-alpine` with change-cause
`initial deploy`.

## 1. Scale to 5 replicas

```bash
kubectl -n q04-ns scale deployment q04-deploy --replicas=5
```

## 2. Upgrade the image with a change-cause

The `--record` flag is removed, so record the change via the
`kubernetes.io/change-cause` annotation. Order matters: apply the image change
FIRST and let the rollout finish, THEN annotate — the controller copies the
deployment's current change-cause onto the *current* revision's ReplicaSet at
every sync, so annotating before the rollout would overwrite the first
revision's `initial deploy`:

```bash
kubectl -n q04-ns set image deployment q04-deploy nginx=nginx:1.29-alpine
kubectl -n q04-ns rollout status deployment q04-deploy
kubectl -n q04-ns annotate deployment q04-deploy \
  kubernetes.io/change-cause='upgrade to nginx 1.29' --overwrite
```

## 3. Roll back to the previous revision

```bash
kubectl -n q04-ns rollout undo deployment q04-deploy
kubectl -n q04-ns rollout status deployment q04-deploy
```

`rollout undo` restores the pod template of the previous revision — it does not
touch the replica count, so the deployment keeps serving 5 replicas.

Verify the result:

```bash
kubectl -n q04-ns get deploy q04-deploy    # READY 5/5, image nginx:1.27-alpine
kubectl -n q04-ns rollout history deployment q04-deploy
# REVISION  CHANGE-CAUSE
# 2         upgrade to nginx 1.29
# 3         initial deploy     <- rev1's RS is reused for the rollback
#                            and keeps its recorded change-cause
kubectl -n q04-ns get deploy q04-deploy -o jsonpath='{.spec.template.spec.containers[0].image}'
# nginx:1.27-alpine
```
