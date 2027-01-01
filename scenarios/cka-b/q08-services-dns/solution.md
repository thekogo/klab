# Solution 8 — Services and Cluster DNS

All commands against **cluster1**.

## 1. Named container port

`kubectl -n b08-ns edit deploy b08-web`, or as a patch:

```bash
kubectl config use-context cluster1
kubectl -n b08-ns patch deploy b08-web -p \
  '{"spec":{"template":{"spec":{"containers":[{"name":"nginx","ports":[{"name":"http","containerPort":80,"protocol":"TCP"}]}]}}}}'
kubectl -n b08-ns rollout status deploy/b08-web
```

## 2. NodePort service

`kubectl expose` has no option for the node port. Generate the YAML with it, or
write the manifest directly:

```bash
kubectl apply -f - <<'YAML'
apiVersion: v1
kind: Service
metadata:
  name: b08-np
  namespace: b08-ns
spec:
  type: NodePort
  selector:
    app: b08-web
  ports:
  - port: 8080
    targetPort: http
    nodePort: 30808
YAML
kubectl -n b08-ns get endpointslices
```

## 3. Headless service

```bash
kubectl -n b08-ns expose deploy b08-web --name=b08-headless --port=80 --target-port=80 --cluster-ip=None
```

## 4. DNS lookup

A headless service has no virtual IP, so DNS returns one A record per ready pod.
Do this after the rollout of step 1, because new pods get new addresses.

```bash
sleep 5
kubectl -n b08-ns exec b08-client -- \
  nslookup b08-headless.b08-ns.svc.cluster.local > /tmp/klab-b08/headless.txt
cat /tmp/klab-b08/headless.txt
kubectl -n b08-ns get pods -l app=b08-web -o wide     # same addresses
```

## 5. ExternalName service

```bash
kubectl -n b08-ns create service externalname b08-ext --external-name=example.com
```
