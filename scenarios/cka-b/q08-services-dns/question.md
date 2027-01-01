# Question 8 — Services and Cluster DNS

The deployment `b08-web` in namespace `b08-ns` on **cluster1** is not reachable
through any service yet. The pod `b08-client` (busybox) in the same namespace is
available for tests.

1. Change the deployment `b08-web` so that its container `nginx` declares the
   container port `80/TCP` with the name `http`.
2. Create a `NodePort` service `b08-np` for the deployment: service port `8080`,
   node port `30808`. The target port must refer to the container port by
   **name**.
3. Create a **headless** service `b08-headless` for the same pods on port `80`.
4. From the pod `b08-client`, resolve the fully qualified name of
   `b08-headless` and save the output of `nslookup` to
   `/tmp/klab-b08/headless.txt` on your local machine (the directory exists).
5. Create a service `b08-ext` that makes the external name `example.com`
   available as `b08-ext.b08-ns.svc.cluster.local` through a DNS CNAME record.
