# Question 12 — Pod Keeps Restarting

On **cluster1**, the pod `q12-pod` in namespace `q12-ns` keeps restarting even
though the nginx webserver inside it is perfectly healthy. On-call is tired of
the restart alerts.

Work in namespace `q12-ns` on `cluster1`.

1. Find out why the pod is restarting (inspect the pod's events, logs and
   probe configuration) and fix the pod so the liveness probe targets the
   port nginx actually listens on (port 80).
2. Confirm the restarts have stopped (restart count stays low).
3. Confirm the pod is in phase `Running`.
