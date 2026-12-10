# Question 4 — Rollout Management Under Pressure

The `web` team runs deployment `q04-deploy` in namespace `q04-ns` (already
created) on **cluster1**, currently at 3 replicas of `nginx:1.27-alpine`.
Traffic is ramping up and an upgrade needs to be reverted cleanly — your
rollout history must stay auditable.

1. Scale the deployment to `5` replicas.
2. Update the container image to `nginx:1.29-alpine`, recording the change with
   the change-cause `upgrade to nginx 1.29`.
3. Roll the deployment back to the previous revision so the running image is
   `nginx:1.27-alpine` again, while keeping `5` replicas running.
