# Solution 1 — Team Project Access

All commands against `cluster1`. Quick alias worth setting in the real exam:
`alias k=kubectl`.

## 1. ServiceAccount

```bash
kubectl create sa jupiter-sa -n project-jupiter
```

## 2. Role with full permissions on 3 resources

Imperative one-liner (fastest in the exam):

```bash
kubectl create role jupiter-role -n project-jupiter \
  --verb=* --resource=pods,deployments,services
```

## 3. RoleBinding

```bash
kubectl create rolebinding jupiter-rb -n project-jupiter \
  --role=jupiter-role --serviceaccount=project-jupiter:jupiter-sa
```

## 4. Cluster-wide PV list permission

ClusterRole + ClusterRoleBinding:

```bash
kubectl create clusterrole jupiter-pv-cr --verb=list --resource=persistentvolumes
kubectl create clusterrolebinding jupiter-pv-crb \
  --clusterrole=jupiter-pv-cr --serviceaccount=project-jupiter:jupiter-sa
```

Note: a ClusterRoleBinding is required because PVs are cluster-scoped — a
namespaced Role can never grant access to them.

## 5. Pod using the ServiceAccount

```bash
kubectl run jupiter-pod -n project-jupiter \
  --image=nginx:1.29-alpine --overrides='
{
  "spec": {
    "serviceAccountName": "jupiter-sa"
  }
}'
```

(`kubectl run` has no `--serviceaccount` flag anymore, so use `--overrides`,
or generate a YAML with `--dry-run=client -o yaml` and add
`serviceAccountName` under `spec`.)

Verify:

```bash
kubectl get pod jupiter-pod -n project-jupiter -o jsonpath='{.spec.serviceAccountName}'
# jupiter-sa

# functional check of the permissions:
kubectl --as=system:serviceaccount:project-jupiter:jupiter-sa \
  get deploy -n project-jupiter        # allowed
kubectl --as=system:serviceaccount:project-jupiter:jupiter-sa \
  get pv                               # allowed
kubectl --as=system:serviceaccount:project-jupiter:jupiter-sa \
  delete pod -n kube-system x          # forbidden
```
