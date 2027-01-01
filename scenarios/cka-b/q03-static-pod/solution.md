# Solution 3 — Static Pods

All `kubectl` commands against **cluster1**.

## 1. Create the static pod

Generate the manifest locally:

```bash
kubectl config use-context cluster1
kubectl -n b03-ns run b03-static --image=nginx:1.29-alpine --port=80 \
  --labels=app=b03-static --dry-run=client -o yaml
```

Find the directory the kubelet watches, then save the manifest there **on the
node** and add the CPU request:

```sh
ssh cluster1-worker1
grep staticPodPath /var/lib/kubelet/config.yaml   # /etc/kubernetes/manifests

cat > /etc/kubernetes/manifests/b03-static.yaml <<'YAML'
apiVersion: v1
kind: Pod
metadata:
  name: b03-static
  namespace: b03-ns
  labels:
    app: b03-static
spec:
  containers:
  - name: b03-static
    image: nginx:1.29-alpine
    ports:
    - containerPort: 80
    resources:
      requests:
        cpu: 50m
YAML
exit
```

The kubelet starts the pod by itself and publishes a read-only *mirror pod*
whose name ends in the node name:

```bash
sleep 25
kubectl -n b03-ns get pods -o wide
```

## 2. NodePort service

`kubectl create service` and `expose` cannot set the node port together with a
custom selector, so write the manifest:

```bash
kubectl apply -f - <<'YAML'
apiVersion: v1
kind: Service
metadata:
  name: b03-svc
  namespace: b03-ns
spec:
  type: NodePort
  selector:
    app: b03-static
  ports:
  - port: 80
    targetPort: 80
    nodePort: 30803
YAML
```

## 3. Remove the leftover pod

A pod name ending in the node name and an owner of kind `Node` identify a static
pod. Deleting it through the API only removes the mirror; the kubelet recreates
it as long as the manifest file exists.

```bash
kubectl -n b03-ns get pods -o custom-columns=NAME:.metadata.name,OWNER:.metadata.ownerReferences[0].kind
```

The file name does not have to match the pod name, so search by content:

```sh
ssh cluster1-worker2
grep -l b03-legacy /etc/kubernetes/manifests/*    # node-agent.yaml
rm /etc/kubernetes/manifests/node-agent.yaml
exit
```
