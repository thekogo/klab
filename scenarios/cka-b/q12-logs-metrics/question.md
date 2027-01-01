# Question 12 — Logs, Metrics and a Broken Rollout

Several problems were reported for namespace `b12-ns` on **cluster1**. Save all
files in `/tmp/klab-b12/` on your local machine (already created).

1. The pod `b12-checkout` has several containers. One of them logs lines
   containing `ERROR`. Save exactly these lines to `/tmp/klab-b12/errors.log`.
2. The pod `b12-flaky` is running now, but its container crashed once before.
   Save the log of the **crashed** container instance to
   `/tmp/klab-b12/crash.log`.
3. Find the pod with label `app=b12-worker` that uses the most CPU and write only
   its name to `/tmp/klab-b12/top-cpu.txt`.
4. The deployment `b12-orders` never becomes available. Fix the deployment so
   that both replicas are available. Do not change the ConfigMap
   `b12-orders-config`.
