# Solution 13 — Node NotReady

All `kubectl` commands against **cluster2**.

## 1. Find the cause and repair it

```bash
kubectl config use-context cluster2
kubectl get nodes                      # NotReady
kubectl describe nodes | grep -A8 Conditions:   # Kubelet stopped posting node status.
```

The kubelet is the component that reports the node status, so continue on the
node:

```sh
ssh cluster2-master1
systemctl status kubelet               # inactive (dead), disabled
systemctl start kubelet
systemctl status kubelet               # activating (auto-restart): it crashes
journalctl -u kubelet --no-pager | tail -20
# ... unable to load client CA file /etc/kubernetes/pki/ca-cluster2.crt: no such file or directory
```

The path comes from the kubelet's configuration file. Compare it with the files
that exist and correct it:

```sh
ls /etc/kubernetes/pki/*.crt
grep clientCAFile /var/lib/kubelet/config.yaml
sed -i 's#/etc/kubernetes/pki/ca-cluster2.crt#/etc/kubernetes/pki/ca.crt#' /var/lib/kubelet/config.yaml
systemctl restart kubelet
```

## 2. Start at boot

`start` only affects the running system; `enable` is needed for the next boot.

```sh
systemctl enable kubelet
systemctl is-enabled kubelet
exit
```

## 3. Check

```bash
kubectl wait --for=condition=Ready nodes --all --timeout=90s
kubectl -n b13-ns wait --for=condition=Ready pod/b13-check --timeout=90s
kubectl -n b13-ns get pod b13-check
```

The control-plane pods kept running the whole time: a stopped kubelet does not
stop existing containers, it only stops managing them.
