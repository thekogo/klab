# Question 7 — Migrate from Ingress to Gateway API

The shop in namespace `b07-ns` on **cluster1** is published through the Ingress
`b07-ing`. Replace it with Gateway API resources. The Gateway API CRDs and the
GatewayClass `b07-gc` are already installed.

No gateway controller is running in this cluster, so only the resources are
graded; they will not receive an address or traffic.

1. Create a Gateway `b07-gateway` in `b07-ns` using the GatewayClass `b07-gc`,
   with one listener named `https`: protocol `HTTPS`, port `443` and the same
   hostname as the existing Ingress. TLS is terminated with the same Secret the
   Ingress uses. Only routes from the same namespace may attach.
2. Create an HTTPRoute `b07-route` for the same hostname, attached to the
   listener `https` of that Gateway. It must keep the routing of the Ingress:
   path prefix `/` goes to service `b07-web`.
3. In the same HTTPRoute, requests with path prefix `/api` must be split:
   `80%` to `b07-api-v1` and `20%` to `b07-api-v2`, both on port `8080`.
4. Delete the Ingress `b07-ing` once everything has been migrated.
