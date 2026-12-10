# Question 10 — Pods Keep Crashing

Your team shipped a new deployment `q10-deploy` in namespace `q10-ns` on
**cluster1**, but the pods crash shortly after starting every time. The team
lead pinged you: *"the app is down again, can you take a look?"*

Work in namespace `q10-ns` on `cluster1`.

1. Use `kubectl logs` and/or pod events to identify the error type that is
   crashing the container, then fix the deployment **without deleting it**
   (edit or patch it in place).
2. Confirm the pods of `q10-deploy` are Running.
3. Confirm the rollout of the deployment is complete.
