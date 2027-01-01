# Solution 14 — Expose the Web App via Ingress

All commands against `cluster1`, namespace `q14-ns`.

## 1. Create the Ingress

```bash
kubectl get ingressclass   # confirm the class name: nginx

kubectl -n q14-ns create ingress q14-ing \
  --class=nginx \
  --rule="q14.app/*=q14-svc:80"

# imperative form defaults to pathType Prefix; to be explicit, use YAML:
kubectl -n q14-ns create ingress q14-ing --class=nginx \
  --rule="q14.app/*=q14-svc:80" --dry-run=client -o yaml > /tmp/q14-ing.yaml
# edit: pathType: Prefix under http.paths[0]
kubectl apply -f /tmp/q14-ing.yaml
```

Verify:

```bash
kubectl -n q14-ns get ingress q14-ing -o yaml
# ingressClassName: nginx
# host: q14.app -> service: q14-svc, port 80, pathType Prefix
```

## 2. Self-signed TLS secret

```bash
openssl req -x509 -nodes -newkey rsa:2048 -days 365 \
  -keyout /tmp/q14.key -out /tmp/q14.crt \
  -subj "/CN=secure.q14.app" \
  -addext "subjectAltName=DNS:secure.q14.app"

kubectl -n q14-ns create secret tls q14-tls \
  --cert=/tmp/q14.crt --key=/tmp/q14.key
```

Verify:

```bash
kubectl -n q14-ns get secret q14-tls
# TYPE: kubernetes.io/tls, keys: tls.crt, tls.key
openssl x509 -in /tmp/q14.crt -noout -subject
# subject: CN = secure.q14.app
```

## 3. TLS Ingress

```bash
kubectl -n q14-ns get ingress q14-ing -o yaml > /tmp/q14-ing-tls.yaml
# rename to q14-ing-tls, change the rule host to secure.q14.app and add:
# spec:
#   tls:
#   - hosts:
#     - secure.q14.app
#     secretName: q14-tls
vim /tmp/q14-ing-tls.yaml
kubectl apply -f /tmp/q14-ing-tls.yaml
```

(klab creates the `nginx` IngressClass but installs no ingress controller, so verification is based on the resource
fields, not live traffic. If you installed ingress-nginx yourself, its admission
webhook rejects two Ingresses with the same host and path, which is why the TLS
Ingress has its own host.)

```bash
kubectl -n q14-ns get ingress
# NAME           CLASS   HOSTS            ADDRESS   PORTS
# q14-ing        nginx   q14.app                    80
# q14-ing-tls    nginx   secure.q14.app             80, 443
```
