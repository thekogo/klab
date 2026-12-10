# Question 1 — Team Project Access

A new team **project-jupiter** is starting to work on **cluster1**. They should only
be allowed to manage deployments, services and pods in their own namespace, and
run read-only operations everywhere else.

All resources in this question use the namespace `project-jupiter` (already created)
and `cluster1` unless stated differently.

1. Create a service account `jupiter-sa` in namespace `project-jupiter`.
2. Create a role `jupiter-role` in namespace `project-jupiter` which grants full
   permissions (`*` verbs) for `deployments`, `services` and `pods`.
3. Bind the role to the service account so it takes effect in namespace
   `project-jupiter`. Use role binding name `jupiter-rb`.
4. Additionally, grant the service account cluster-wide permission to list all
   persistent volumes in the cluster. Use cluster role `jupiter-pv-cr` and cluster
   role binding `jupiter-pv-crb`.
5. Create a pod `jupiter-pod` in namespace `project-jupiter` using image
   `nginx:1.29-alpine` that uses the service account `jupiter-sa`. Verify the pod
   is running.
