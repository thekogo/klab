# Solution 2 — Manage Releases with Helm

All commands against **cluster1**.

## 1. Install

Look at the available values first, then override only what you need.

```bash
kubectl config use-context cluster1
helm show values /tmp/klab-b02/webapp
helm -n b02-ns install b02-web /tmp/klab-b02/webapp --set replicaCount=2
```

## 2. Upgrade

`helm upgrade` with `--set` starts from the chart defaults again (unless you add
`--reuse-values`), so pass every value you want.

```bash
helm -n b02-ns upgrade b02-web /tmp/klab-b02/webapp \
  --set replicaCount=3 --set image.tag=1.29-alpine
helm -n b02-ns history b02-web
kubectl -n b02-ns rollout status deploy/b02-web
```

## 3. Roll back the broken release

```bash
kubectl -n b02-ns get pods                       # b02-api: ImagePullBackOff
helm -n b02-ns history b02-api
helm -n b02-ns get values b02-api --revision 2   # tag typo: 1.29-alpnie
helm -n b02-ns rollback b02-api 1
helm -n b02-ns history b02-api                   # revision 3: "Rollback to 1"
kubectl -n b02-ns rollout status deploy/b02-api
```

`kubectl rollout undo` would also repair the pods, but Helm would still have the
broken revision recorded as current.

## 4. Render without installing

```bash
helm template b02-preview /tmp/klab-b02/webapp -n b02-ns \
  --set service.type=NodePort > /tmp/klab-b02/rendered.yaml
grep -A1 'type:' /tmp/klab-b02/rendered.yaml
```
