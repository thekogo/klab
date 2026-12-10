# Solution 16 — Custom Resource and Mini Operator

All commands against `cluster2` (`kubectl config use-context cluster2`).
Quick alias: `alias k=kubectl`.

## 1. The CRD

Write the manifest (imperative `kubectl create` has no good CRD shortcut):

```bash
cat <<'EOF' | kubectl apply -f -
apiVersion: apiextensions.k8s.io/v1
kind: CustomResourceDefinition
metadata:
  name: widgets.q16.example.com
spec:
  group: q16.example.com
  scope: Namespaced
  names:
    kind: Widget
    plural: widgets
    singular: widget
    shortNames:
    - wg
  versions:
  - name: v1alpha1
    served: true
    storage: true
    schema:
      openAPIV3Schema:
        type: object
        properties:
          spec:
            type: object
            required: [size]
            properties:
              size:
                type: string
              power:
                type: integer
EOF
```

Wait for it to be established:

```bash
kubectl get crd widgets.q16.example.com
# NAME                      CREATED AT
# widgets.q16.example.com   ...
kubectl wait --for condition=established --timeout=60s crd/widgets.q16.example.com
```

## 2. The two Widgets

```bash
cat <<'EOF' | kubectl apply -f -
apiVersion: q16.example.com/v1alpha1
kind: Widget
metadata:
  name: q16-small
  namespace: q16-ns
spec:
  size: S
  power: 10
---
apiVersion: q16.example.com/v1alpha1
kind: Widget
metadata:
  name: q16-large
  namespace: q16-ns
spec:
  size: XL
  power: 100
EOF

kubectl get widgets -n q16-ns     # also: kubectl get wg -n q16-ns
```

## 3. The mini operator

Create the service account and deployment:

```bash
kubectl create sa q16-operator-sa -n q16-ns

cat <<'EOF' | kubectl apply -f -
apiVersion: apps/v1
kind: Deployment
metadata:
  name: q16-operator
  namespace: q16-ns
spec:
  replicas: 1
  selector:
    matchLabels:
      app: q16-operator
  template:
    metadata:
      labels:
        app: q16-operator
    spec:
      serviceAccountName: q16-operator-sa
      containers:
      - name: operator
        image: busybox:1.36
        command: ["sh", "-c", "while true; do sleep 30; done"]
EOF
```

Verify it becomes available:

```bash
kubectl -n q16-ns get deploy q16-operator
kubectl -n q16-ns rollout status deploy/q16-operator
```
