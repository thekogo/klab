# Solution 4 — Application Configuration

All commands against **cluster1**.

## 1. ConfigMap from a literal and a file

`--from-file` uses the file name as the key.

```bash
kubectl config use-context cluster1
kubectl -n b04-ns create configmap b04-config \
  --from-literal=APP_MODE=production --from-file=/tmp/klab-b04/app.properties
```

## 2. Secret

Use single quotes so the shell leaves the `!` alone.

```bash
kubectl -n b04-ns create secret generic b04-secret \
  --from-literal=DB_USER=klab --from-literal=DB_PASSWORD='S3cure-b04!'
```

## 3. Pod

`items` limits the volume to one key; without it, `APP_MODE` would appear as a
file too.

```bash
kubectl apply -f - <<'YAML'
apiVersion: v1
kind: Pod
metadata:
  name: b04-app
  namespace: b04-ns
spec:
  containers:
  - name: app
    image: busybox:1.36
    command: ["sleep", "3600"]
    env:
    - name: APP_MODE
      valueFrom:
        configMapKeyRef: {name: b04-config, key: APP_MODE}
    - name: DB_PASSWORD
      valueFrom:
        secretKeyRef: {name: b04-secret, key: DB_PASSWORD}
    volumeMounts:
    - name: config
      mountPath: /etc/app
    - name: db
      mountPath: /etc/db
      readOnly: true
  volumes:
  - name: config
    configMap:
      name: b04-config
      items:
      - key: app.properties
        path: app.properties
  - name: db
    secret:
      secretName: b04-secret
      defaultMode: 0400
YAML
kubectl -n b04-ns wait --for=condition=Ready pod/b04-app --timeout=60s
```

## 4. Change an immutable ConfigMap

Neither the data nor the `immutable` field can be edited, so the object has to
be deleted and created again. Stop the pods **first**:

```bash
kubectl -n b04-ns get cm b04-flags -o yaml > /tmp/klab-b04/flags.yaml
sed -i 's/FEATURE_X: .*/FEATURE_X: "on"/' /tmp/klab-b04/flags.yaml

kubectl -n b04-ns scale deploy/b04-web --replicas=0
kubectl -n b04-ns wait --for=delete pod -l app=b04-web --timeout=60s
kubectl replace --force -f /tmp/klab-b04/flags.yaml
kubectl -n b04-ns scale deploy/b04-web --replicas=2
kubectl -n b04-ns rollout status deploy/b04-web
kubectl -n b04-ns exec deploy/b04-web -- printenv FEATURE_X     # on
```

Why is `kubectl rollout restart` not enough? The kubelet does not watch
immutable ConfigMaps. It keeps its cached copy as long as any pod on the node
uses the ConfigMap. During a rolling restart the old pods are still there, so
the new pods can start with the old value `off`. In production, avoid this by
creating a ConfigMap with a new name and changing the reference.

Quote `"on"`: unquoted, YAML 1.1 parsers read it as a boolean and the API
rejects the ConfigMap.
