# Solution 13 — Control-Plane Component Down

All commands against `cluster2`; node work via `ssh cluster2-master1`.

## 1. Identify and restore the broken component

```bash
kubectl get pods -n kube-system
# everything Running EXCEPT: kube-scheduler-cluster2-control-plane missing

kubectl -n kube-system get pods | grep -E 'scheduler|controller|apiserver|etcd'
# no scheduler pod at all

ssh cluster2-master1
crictl ps -a | grep scheduler
# no scheduler container running

ls /etc/kubernetes/manifests/
# etcd.yaml  kube-apiserver.yaml  kube-controller-manager.yaml
# kube-scheduler.yaml MISSING  <- static pod manifest was removed

# a backup exists from the incident:
ls /var/backups/q13-kube-scheduler.yaml
cp /var/backups/q13-kube-scheduler.yaml /etc/kubernetes/manifests/kube-scheduler.yaml
```

The kubelet on the control-plane node watches `/etc/kubernetes/manifests/` and
recreates the static pod automatically:

```bash
crictl ps | grep scheduler        # container comes up within seconds
exit
```

## 2. Scheduler pod Running again

```bash
kubectl -n kube-system get pods -l component=kube-scheduler
# NAME                                    READY   STATUS    RESTARTS
# kube-scheduler-cluster2-control-plane   1/1     Running   0
```

## 3. New pods schedule again

```bash
kubectl -n q13-ns run test --image=busybox:1.36 --restart=Never -- sleep 300
kubectl -n q13-ns get pod test -w
# STATUS: Pending -> Running
kubectl -n q13-ns delete pod test
```
