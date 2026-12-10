# Question 8 — Lock Down the Backend with NetworkPolicies

In namespace `q08-ns` on **cluster1** three pods are running:
`q08-frontend` (label `app=frontend`), `q08-backend` (label `app=backend`) and
`q08-client` (label `app=client`, a busybox box you don't trust). The backend
is reachable in-cluster through the service `q08-backend-svc` (port 80).
Right now any pod can talk to the backend — lock it down.

1. Create a NetworkPolicy named `q08-backend-policy` in namespace `q08-ns`
   that selects the pods with label `app=backend` and allows ingress ONLY
   from pods with label `app=frontend`, and only on TCP port `80`. All other
   ingress to the backend must be denied.
2. Create a NetworkPolicy named `q08-dns-policy` in namespace `q08-ns` that
   selects ALL pods in the namespace and allows egress DNS traffic (UDP and
   TCP on port `53`) to the kube-dns pods (`k8s-app=kube-dns`) in namespace
   `kube-system`, plus egress TCP port `80` to the other pods of `q08-ns`
   (so the frontend can still reach the backend). DNS in the namespace must
   keep working after you apply it.
3. Prove the isolation works: from `q08-frontend`, `wget -qO- -T3 -t1
   http://q08-backend-svc` must succeed, and from `q08-client` the same wget
   must time out / fail.
