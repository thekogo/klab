# Question 2 — Manage Releases with Helm

The platform team ships its web app as a Helm chart. The chart is on your local
machine at `/tmp/klab-b02/webapp`. Do not modify the chart files; use values
instead.

Work in namespace `b02-ns` on **cluster1** (already created).

1. Install the chart as release `b02-web` with `2` replicas.
2. Upgrade the release `b02-web` to image tag `1.29-alpine` and `3` replicas.
   The change must be a new revision of the same release.
3. The release `b02-api` is already installed, but its last upgrade broke the
   app. Roll the release back to the last working revision with Helm.
4. Render the chart as release `b02-preview` for namespace `b02-ns` with
   `service.type` set to `NodePort` and save the manifests to
   `/tmp/klab-b02/rendered.yaml`. Do **not** install this release.
