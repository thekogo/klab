# Question 6 — Pin Workloads to a Tainted Worker

The platform team hardened **cluster1**: the node `cluster1-worker` now carries
the taint `q06-role=worker:NoSchedule`. Your team's web cache pods must run on
that node and nowhere else, and they must not be able to starve it.

All resources in this question use the namespace `q06-ns` (already created)
and **cluster1** unless stated differently.

1. Create a deployment `q06-deploy` in namespace `q06-ns` running image
   `nginx:1.29-alpine` with `3` replicas.
2. Make sure every pod of the deployment:
   - tolerates the taint `q06-role=worker:NoSchedule`, and
   - is scheduled ONLY on the node `cluster1-worker` (use a node selector on
     `kubernetes.io/hostname`).
   Verify all 3 pods are `Running` on `cluster1-worker`.
3. Set resource requests of `cpu: 50m` and `memory: 64Mi` and resource limits
   of `cpu: 100m` and `memory: 128Mi` on the deployment's containers.
