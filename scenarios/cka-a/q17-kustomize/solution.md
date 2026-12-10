# Solution 17 — Kustomize Overlay

All commands against `cluster1` (`kubectl config use-context cluster1`).
Inspect the base first — you never edit it:

```bash
ls /tmp/klab-q17/base/
cat /tmp/klab-q17/base/kustomization.yaml
```

## 1. Build the overlay

`namePrefix`, `commonLabels` and `namespace` are plain kustomization fields;
the replica change needs a patch:

```bash
mkdir -p /tmp/klab-q17/overlays/prod

cat >/tmp/klab-q17/overlays/prod/kustomization.yaml <<'EOF'
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources:
- ../../base
namePrefix: q17-
namespace: q17-ns
commonLabels:
  env: prod
patches:
- path: replica-patch.yaml
  target:
    kind: Deployment
    name: q17-app
EOF

cat >/tmp/klab-q17/overlays/prod/replica-patch.yaml <<'EOF'
- op: replace
  path: /spec/replicas
  value: 4
EOF
```

(A JSON6902 patch as above works; an inline strategic-merge patch
`patches: |- path: ... replicas: 4` also works. On newer kustomize,
`labels: - pairs: {env: prod} includeSelectors: false ...` is preferred
over the deprecated `commonLabels` — both add the label to resources and
templates and pass this task.)

Check what the overlay produces before applying:

```bash
kubectl kustomize /tmp/klab-q17/overlays/prod
```

## 2. Apply the overlay

```bash
kubectl apply -k /tmp/klab-q17/overlays/prod
```

Verify:

```bash
kubectl -n q17-ns get deploy q17-q17-app
kubectl -n q17-ns get deploy q17-q17-app -o jsonpath='{.spec.replicas}'
# 4
kubectl -n q17-ns get svc q17-q17-app
kubectl -n q17-ns get all --show-labels | grep q17
```
