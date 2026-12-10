# Question 9 — Broken Service

Users report that requests to the web service in namespace `q09-ns` on
**cluster1** time out. Diagnosis so far: the service has NO endpoints, so no
pod ever receives the traffic. The deployment `q09-deploy` (3 replicas,
image `httpd:2.4-alpine`) and the service `q09-svc` (port 80) already exist,
but the service was created sloppily.

1. Fix the selector of service `q09-svc` so it matches the pods of the
   deployment (inspect the pod labels first).
2. Fix the service so traffic is forwarded to the port the httpd containers
   actually listen on.
3. Prove the repair: create a debug pod `q09-check` in namespace `q09-ns`
   from image `busybox:1.36` running `sleep 3600`, then from inside it fetch
   `http://q09-svc` — the response must be the httpd default page.
