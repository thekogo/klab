# Question 1 — Client Certificate for a New User

A new developer needs personal access to **cluster1**, authenticated with a
client certificate that is signed by the cluster's own CA. The developer's
username is `b01-dana` and belongs to the group `b01-devs`.

Work in namespace `b01-ns` (already created) and store all files in
`/tmp/klab-b01/` on your local machine (already created).

1. Generate a private key `/tmp/klab-b01/dana.key` and a certificate signing
   request `/tmp/klab-b01/dana.csr` for user `b01-dana` in group `b01-devs`.
2. Create a `CertificateSigningRequest` named `b01-dana` for the signer
   `kubernetes.io/kube-apiserver-client` with a requested lifetime of 24 hours.
   Approve it and save the issued certificate (PEM) to
   `/tmp/klab-b01/dana.crt`.
3. Create a role `b01-dev-role` in `b01-ns` that allows `get`, `list` and
   `watch` on `pods` and `get` on `pods/log`. Bind it to the **group**
   `b01-devs` with the role binding `b01-dev-rb`.
4. Create a self-contained kubeconfig `/tmp/klab-b01/dana.kubeconfig` for this
   user. Its current context must point to cluster1 with default namespace
   `b01-ns`. Listing pods with it must work; listing secrets must be forbidden.
