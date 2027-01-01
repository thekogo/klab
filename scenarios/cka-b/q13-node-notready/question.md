# Question 13 — Node NotReady

The only node of **cluster2** is reported as `NotReady`. The API server still
answers, but new pods on this node do not start.

You have SSH access to the node: `ssh cluster2-master1`.

1. Find out why the node is `NotReady` and repair the node component responsible,
   so that it runs without restarting over and over.
2. Make sure this component also starts automatically after a reboot of the
   node.
3. The node must become `Ready`, and the pod `b13-check` in namespace `b13-ns`,
   which is assigned to this node, must become `Running`.
