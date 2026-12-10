# Question 16 — Custom Resource and Mini Operator

Your team wants to manage custom "Widget" objects on **cluster2**. Build the
extension yourself: first the API definition, then some objects, then a small
operator workload that represents the reconciliation loop.

All resources in this question belong to **cluster2** (`kubectl config use-context
cluster2`). Namespaced resources use the namespace `q16-ns` (already created).

1. Create a CustomResourceDefinition `widgets.q16.example.com` with:
   - scope: `Namespaced`
   - group: `q16.example.com`, version: `v1alpha1`
   - kind: `Widget`, plural: `widgets`, singular: `widget`, shortNames: `wg`
   - spec fields: `size` (string, required) and `power` (integer)
   Wait until the CRD is `Established`.
2. Create two Widgets in namespace `q16-ns`:
   - `q16-small` with `size: S` and `power: 10`
   - `q16-large` with `size: XL` and `power: 100`
3. Deploy the operator in namespace `q16-ns`: a Deployment `q16-operator`
   using image `busybox:1.36` whose container runs the command
   `sh -c 'while true; do sleep 30; done'`, with 1 replica, service account
   `q16-operator-sa` and pod label `app=q16-operator`. The Deployment must
   become available.
