# Question 17 — Kustomize Overlay

A base set of manifests for the app **q17-app** lives on the local filesystem
at `/tmp/klab-q17/base/` (a Deployment and a Service plus
`kustomization.yaml`). The base must stay untouched — every change goes into
a kustomize overlay.

All cluster resources in this question belong to **cluster1**
(`kubectl config use-context cluster1`).

1. Create an overlay at `/tmp/klab-q17/overlays/prod` (with its own
   `kustomization.yaml`) that references the base and, without editing any
   base file:
   - prefixes all resource names with `q17-`
   - adds the label `env=prod` to all resources (and their templates)
   - sets the target namespace to `q17-ns`
   - scales the Deployment to 4 replicas
2. Render the overlay and apply it to cluster1 into namespace `q17-ns`
   (the namespace already exists).
