# Solution 5 — Sidecar and Init Containers

All commands against **cluster1**.

A native sidecar is an entry in `initContainers` with `restartPolicy: Always`.
Init containers start in list order. Kubernetes waits for a normal one to
*finish*, but for a sidecar only to *start*, so the order `prepare`,
`log-shipper` gives exactly the required sequence.

## 1–3. Edit the deployment

In the exam use `kubectl -n b05-ns edit deploy b05-app`. The same change as a
patch:

```bash
kubectl config use-context cluster1
cat > /tmp/b05-patch.yaml <<'YAML'
spec:
  template:
    spec:
      volumes:
      - name: logs
        emptyDir: {}
      initContainers:
      - name: prepare
        image: busybox:1.36
        command: ["sh", "-c", "echo 'prepared by init' > /var/log/app/app.log"]
        volumeMounts:
        - name: logs
          mountPath: /var/log/app
      - name: log-shipper
        image: busybox:1.36
        restartPolicy: Always
        command: ["sh", "-c", "tail -n +1 -F /var/log/app/app.log"]
        volumeMounts:
        - name: logs
          mountPath: /var/log/app
      containers:
      - name: app
        volumeMounts:
        - name: logs
          mountPath: /var/log/app
YAML
kubectl -n b05-ns patch deploy b05-app --patch-file /tmp/b05-patch.yaml
```

## 4. Check

```bash
kubectl -n b05-ns rollout status deploy/b05-app
kubectl -n b05-ns get pods          # READY 2/2: the sidecar is counted
sleep 5
kubectl -n b05-ns logs deploy/b05-app -c log-shipper
# prepared by init
# ... b05 heartbeat
```

If `log-shipper` has no `restartPolicy: Always`, it is an ordinary init
container that never finishes and the pod hangs in `Init:1/2`.
