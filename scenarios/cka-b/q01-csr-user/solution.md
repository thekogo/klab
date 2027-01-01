# Solution 1 — Client Certificate for a New User

All commands against **cluster1**.

## 1. Key and CSR

Kubernetes reads the username from the certificate's `CN` and the groups from
its `O` fields.

```bash
kubectl config use-context cluster1
cd /tmp/klab-b01
openssl genrsa -out dana.key 2048
openssl req -new -key dana.key -out dana.csr -subj "/O=b01-devs/CN=b01-dana"
```

## 2. CertificateSigningRequest

`spec.request` is the PEM file, base64-encoded on a single line. 24 hours are
86400 seconds, and `client auth` is mandatory for this signer.

```bash
kubectl apply -f - <<YAML
apiVersion: certificates.k8s.io/v1
kind: CertificateSigningRequest
metadata:
  name: b01-dana
spec:
  request: $(base64 -w0 < dana.csr)
  signerName: kubernetes.io/kube-apiserver-client
  expirationSeconds: 86400
  usages: ["client auth"]
YAML

kubectl certificate approve b01-dana
sleep 2
kubectl get csr b01-dana -o jsonpath='{.status.certificate}' | base64 -d > dana.crt
openssl x509 -in dana.crt -noout -subject -dates
```

A CSR object cannot be edited after creation. If you made a mistake, delete it
and create it again.

## 3. Role and binding to the group

`pods/log` is a separate resource with its own verbs, so it needs a second rule.

```bash
kubectl apply -f - <<YAML
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: b01-dev-role
  namespace: b01-ns
rules:
- apiGroups: [""]
  resources: ["pods"]
  verbs: ["get", "list", "watch"]
- apiGroups: [""]
  resources: ["pods/log"]
  verbs: ["get"]
YAML
kubectl -n b01-ns create rolebinding b01-dev-rb --role=b01-dev-role --group=b01-devs
```

## 4. Kubeconfig

`--embed-certs` makes the file self-contained instead of pointing at paths.

```bash
SERVER=$(kubectl config view --minify -o jsonpath='{.clusters[0].cluster.server}')
kubectl config view --minify --raw -o jsonpath='{.clusters[0].cluster.certificate-authority-data}' | base64 -d > ca.crt

export NEW=/tmp/klab-b01/dana.kubeconfig
kubectl --kubeconfig $NEW config set-cluster cluster1 --server="$SERVER" --certificate-authority=ca.crt --embed-certs=true
kubectl --kubeconfig $NEW config set-credentials b01-dana --client-certificate=dana.crt --client-key=dana.key --embed-certs=true
kubectl --kubeconfig $NEW config set-context dana --cluster=cluster1 --user=b01-dana --namespace=b01-ns
kubectl --kubeconfig $NEW config use-context dana

kubectl --kubeconfig $NEW get pods             # works
kubectl --kubeconfig $NEW get secrets || true  # Error from server (Forbidden)
```
