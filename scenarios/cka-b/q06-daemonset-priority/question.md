# Question 6 — DaemonSet and Pod Priority

The operations team needs a node agent on **every** node of **cluster1** and
wants an important API to win over batch workloads when resources are scarce.

Work in namespace `b06-ns` (already created).

1. Create a DaemonSet `b06-agent` with image `busybox:1.36` and command
   `sleep infinity`, requesting `10m` CPU and `16Mi` memory. It must run on all
   nodes, including the control plane, regardless of any taints.
2. Configure the DaemonSet so that during an update up to `2` nodes may be
   without a running agent at the same time.
3. Create a PriorityClass `b06-high` whose value is exactly **one less** than
   the value of the existing PriorityClass `b06-platform`. It must not become
   the cluster default.
4. Change the existing deployment `b06-api` to use `b06-high` and make sure its
   rollout completes.
