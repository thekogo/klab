# Question 3 — Dynamic Provisioning with a Custom StorageClass

The platform team on **cluster1** wants a dedicated StorageClass for local
volumes that keeps volumes around after their claims are deleted, instead of
using the cluster default.

All resources in this question use the namespace `q03-ns` (already created) and
`cluster1` unless stated differently.

1. Create a StorageClass `q03-local` with provisioner `rancher.io/local-path`,
   volume binding mode `WaitForFirstConsumer` and reclaim policy `Retain`. It
   must NOT become the cluster's default StorageClass.
2. Create a PersistentVolumeClaim `q03-pvc` in namespace `q03-ns` requesting
   `100Mi` with access mode `ReadWriteOnce`, using StorageClass `q03-local`.
3. Create a pod `q03-pod` in namespace `q03-ns` using image `nginx:1.27-alpine`
   that mounts `q03-pvc` at `/usr/share/nginx/html`. Wait for the claim to be
   bound and the pod to be running.
