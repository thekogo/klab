# Question 7 — Horizontal Pod Autoscaler

The platform team deployed `q07-deploy` in namespace `q07-ns` on **cluster1**,
but forgot to set resource requests on it. Because of that the cluster cannot
autoscale the deployment, and it keeps falling over under load.

1. Add a resource request of `cpu: 100m` to the containers of deployment
   `q07-deploy` in namespace `q07-ns`.
2. Create a HorizontalPodAutoscaler named `q07-hpa` in namespace `q07-ns`
   that targets deployment `q07-deploy`, with a minimum of `2` replicas, a
   maximum of `5` replicas, and a target of `40%` average CPU utilization.
3. Confirm the autoscaler is actually working: it must successfully read
   current CPU utilization of the pods (check `kubectl describe hpa` in the
   namespace — no `<unknown>` metrics allowed).

The namespace `q07-ns` and the deployment (2 replicas, image
`nginx:1.29-alpine`) already exist.
