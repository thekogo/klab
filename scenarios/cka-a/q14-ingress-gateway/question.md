# Question 14 — Expose the Web App via Ingress

Your team runs the web app `q14-deploy` behind service `q14-svc` in namespace
`q14-ns` on **cluster1**. The app must be reachable under the hostname
`q14.app` through the cluster's ingress layer (ingress class `nginx`).

Work in namespace `q14-ns` on `cluster1`.

1. Create an `Ingress` named `q14-ing` with ingress class `nginx` that routes
   host `q14.app`, path `/` (pathType `Prefix`) to service `q14-svc` on
   port `80`.
2. The site should also be served over HTTPS, under the hostname
   `secure.q14.app`. Create a TLS secret named `q14-tls` of type
   `kubernetes.io/tls` containing a self-signed certificate for
   `secure.q14.app` (generate the cert/key with `openssl` and create the secret
   from them).
3. Create a second `Ingress` named `q14-ing-tls` with the same class, path,
   pathType and backend as `q14-ing`, but for host `secure.q14.app`, that uses
   the TLS secret `q14-tls` for that host.
