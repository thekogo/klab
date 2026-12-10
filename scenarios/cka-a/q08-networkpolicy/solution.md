# Solution 8 — Lock Down the Backend with NetworkPolicies

All commands against **cluster1**.

## 1. Backend accepts ingress only from the frontend

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: q08-backend-policy
  namespace: q08-ns
spec:
  podSelector:
    matchLabels:
      app: backend
  policyTypes: ["Ingress"]
  ingress:
    - from:
        - podSelector:
            matchLabels:
              app: frontend
      ports:
        - protocol: TCP
          port: 80
```

```bash
kubectl apply -f q08-backend-policy.yaml
```

Because this is the only policy selecting the backend, everything not matched
(client pod, other namespaces) is denied.

## 2. Keep DNS working for all pods

The next policy selects all pods in the namespace and defines egress rules,
which flips every pod in `q08-ns` to default-deny egress. You must therefore
explicitly allow DNS and the frontend→backend traffic, or the namespace
breaks:

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: q08-dns-policy
  namespace: q08-ns
spec:
  podSelector: {}          # all pods in q08-ns
  policyTypes: ["Egress"]
  egress:
    - to:
        - namespaceSelector:
            matchLabels:
              kubernetes.io/metadata.name: kube-system
          podSelector:
            matchLabels:
              k8s-app: kube-dns
      ports:
        - protocol: UDP
          port: 53
        - protocol: TCP
          port: 53
    - to:
        - podSelector: {}   # pods in q08-ns (same namespace)
      ports:
        - protocol: TCP
          port: 80
```

```bash
kubectl apply -f q08-dns-policy.yaml
```

## 3. Prove isolation

```bash
kubectl -n q08-ns exec q08-frontend -- wget -qO- -T3 -t1 http://q08-backend-svc
# succeeds (nginx/html)

kubectl -n q08-ns exec q08-client -- wget -qO- -T3 -t1 http://q08-backend-svc
# wget: download timed out — blocked by q08-backend-policy
```

If DNS lookups start failing (`wget: bad address`) you forgot the UDP/TCP 53
rule to kube-dns; if the frontend now times out too, you forgot the egress
rule allowing TCP 80 to pods in `q08-ns`.
