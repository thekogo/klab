# Solution 9 — Broken Service

All commands against **cluster1**. Symptom first: the service resolves but has
no endpoints, so connections time out.

```bash
kubectl -n q09-ns get endpoints q09-svc
# <none>  <- no addresses, service matches nothing

kubectl -n q09-ns get pods --show-labels
# q09-deploy-xxxx pods carry label app=q09-web
```

## 1. Fix the selector

The service selector said `app=q09-WRONG`. Point it at the real pod label:

```bash
kubectl -n q09-ns patch svc q09-svc -p '{"spec":{"selector":{"app":"q09-web"}}}'
kubectl -n q09-ns get endpoints q09-svc
# now 3 addresses
```

## 2. Fix the targetPort

The pods' containers listen on port 80 (`httpd` default), but the service
forwarded to 8080. Even with a correct selector, traffic would be refused:

```bash
kubectl -n q09-ns patch svc q09-svc -p '{"spec":{"ports":[{"name":"http","port":80,"targetPort":80}]}}'
```

## 3. Prove it from a debug pod

```bash
kubectl run q09-check -n q09-ns --image=busybox:1.36 --restart=Never -- sleep 3600
kubectl -n q09-ns wait --for=condition=Ready pod/q09-check
kubectl -n q09-ns exec q09-check -- wget -qO- -T3 http://q09-svc
```

Expected output starts with:

```html
<html><body><h1>It works!</h1></body></html>
```

(`kubectl exec` into the pod and run `wget -qO- http://q09-svc` interactively
is equivalent; the DNS name `q09-svc` resolves inside the same namespace.)
