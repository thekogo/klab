# Question 9 — StatefulSet with Persistent Storage

A small database needs stable pod names and one volume per replica.

Work in namespace `b09-ns` on **cluster1** (already created).

1. Create a headless service `b09-db` on port `80` that selects the pods with
   label `app=b09-db`.
2. Create a StatefulSet `b09-db` with `3` replicas of `nginx:1.29-alpine`, label
   `app=b09-db`, governed by the service `b09-db`. Each replica gets its own
   volume from a claim template named `data`: storage class `standard`, access
   mode `ReadWriteOnce`, size `100Mi`, mounted at `/data`.
3. Write the text `keep-me` to the file `/data/marker` in pod `b09-db-1`. Then
   delete that pod and make sure the replacement still has the file.
4. Configure the StatefulSet so that PVCs are deleted automatically when it is
   scaled down, but are kept when the StatefulSet itself is deleted. Then scale
   it to `2` replicas.
