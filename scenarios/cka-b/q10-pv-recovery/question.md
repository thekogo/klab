# Question 10 — Recover Data from a Released Volume

Someone deleted the deployment `b10-orders` and its PVC in namespace `b10-ns` on
**cluster1**. The PersistentVolume `b10-pv` still exists with the data on it.
Bring the app back **with its old data**.

1. Make the PersistentVolume `b10-pv` usable again, without deleting it or the
   data on it.
2. Create a PVC `b10-data` in `b10-ns` requesting `200Mi` with access mode
   `ReadWriteOnce` that binds to `b10-pv`.
3. The manifest of the app is on your local machine at
   `/tmp/klab-b10/orders.yaml`. Change it so that the volume `data` uses the PVC
   `b10-data`, and apply it. The app must run and see the old file
   `/data/orders.txt`.
4. To avoid the same accident elsewhere: the PVC `b10-scratch` is bound to a
   dynamically provisioned volume. Make sure this volume is **not** deleted when
   the PVC is deleted. Do not delete the PVC.
