# Question 3 — Static Pods

Some node-level workloads on **cluster1** must run without the scheduler, as
static pods managed directly by the kubelet.

You have SSH access to the nodes: `ssh cluster1-worker1` and
`ssh cluster1-worker2`. Work in namespace `b03-ns` (already created).

1. Create a static pod `b03-static` on node `cluster1-worker1` in namespace
   `b03-ns` with label `app=b03-static`, image `nginx:1.29-alpine`, container
   port `80` and a CPU request of `50m`.
2. Expose it with a `NodePort` service `b03-svc` in `b03-ns`: port `80`, node
   port `30803`.
3. A leftover pod whose name starts with `b03-legacy` runs on
   `cluster1-worker2` in the same namespace. Colleagues have deleted it several
   times with `kubectl`, but it always comes back. Remove it permanently.
