# Question 13 — Control-Plane Component Down

Users report that **new pods never start** on `cluster1` — they stay `Pending`
forever. Deployments that are already running are unaffected, but nothing new
gets scheduled. The on-call engineer suspects a control-plane component is
down on the control-plane node.

You have SSH access to the control-plane node: `ssh cluster2-master1`.

1. Find out which control-plane component is broken and restore it (hint: a
   previous backup of its configuration may exist on the node).
2. Confirm the component's pod is `Running` again in namespace `kube-system`.
3. Confirm new pods can be scheduled again (a test pod becomes `Running`).
