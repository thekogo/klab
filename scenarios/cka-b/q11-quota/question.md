# Question 11 — Deployment Without Pods

The deployment `b11-app` in namespace `b11-ns` on **cluster1** should have `3`
replicas, but not a single pod exists. The ResourceQuota `b11-quota` is a
decision of the platform team and must not be changed.

1. Find out why no pods are created and save the complete error message that
   Kubernetes reports to `/tmp/klab-b11/reason.txt` on your local machine (the
   directory exists).
2. Fix the deployment: give its container a request of `100m` CPU and `64Mi`
   memory and a limit of `200m` CPU and `128Mi` memory. All `3` replicas must
   become available.
3. Create a LimitRange `b11-limits` in `b11-ns` so that containers without any
   resource settings automatically get a request of `50m` CPU and `32Mi` memory
   and a limit of `100m` CPU and `64Mi` memory.
4. Prove it: create a pod `b11-probe` with image `nginx:1.29-alpine` and **no**
   resource settings in its manifest. It must run.
