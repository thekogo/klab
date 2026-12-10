# Question 14 — Expose the Web App via Ingress

Your team runs the web app `q14-deploy` behind service `q14-svc` in namespace
`q14-ns` on **cluster1**. The app must be reachable under the hostname
`q14.app` through the cluster's ingress layer (ingress class `nginx`).

Work in namespace `q14-ns` on `cluster1`.

1. Create an `Ingress` named `q14-ing` with ingress class `nginx` that routes
   host `q14.app`, path `/` (pathType `Prefix`) to service `q14-svc` on
   port `80`.
2. The site should also be served over HTTPS. Create a TLS secret named
   `q14-tls` of type `kubernetes.io/tls` containing a self-signed certificate
   for `q14.app` (generate the cert/key with `openssl` and create the secret
   from them).
3. Create a second `Ingress` named `q14-ing-tls`, identical to `q14-ing`
   (same class, host, path and backend), that additionally uses the TLS secret
   `q14-tls` for host `q14.app`.
