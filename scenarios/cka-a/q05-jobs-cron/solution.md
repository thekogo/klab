# Solution 5 — Batch Processing Night Shift

All commands against `cluster1`, namespace `q05-ns`.

## 1. Job with completions and parallelism

Fastest exam route — generate YAML, then patch the details:

```bash
kubectl create job q05-job -n q05-ns --image=busybox:1.36 --dry-run=client -o yaml > job.yaml
```

Edit to:

```yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: q05-job
  namespace: q05-ns
spec:
  completions: 8
  parallelism: 2
  template:
    spec:
      restartPolicy: Never
      containers:
        - name: q05-job
          image: busybox:1.36
          command: ["echo", "q05-job-done"]
```

Apply and wait:

```bash
kubectl apply -f job.yaml
kubectl -n q05-ns get job q05-job -w    # COMPLETIONS reaches 8/8
```

(`restartPolicy: Never` is mandatory on Jobs — the API rejects anything else
for the pod template except `OnFailure`; the question demands `Never`.)

## 2. CronJob

```bash
kubectl create cronjob q05-cron -n q05-ns --image=busybox:1.36 \
  --schedule='*/11 * * * *' --dry-run=client -o yaml > cron.yaml
```

Edit `spec` to:

```yaml
spec:
  schedule: "*/11 * * * *"
  concurrencyPolicy: Forbid
  successfulJobsHistoryLimit: 2
  failedJobsHistoryLimit: 2
  jobTemplate:
    spec:
      template:
        spec:
          restartPolicy: Never
          containers:
            - name: q05-cron
              image: busybox:1.36
              command: ["echo", "q05-cron-tick"]
```

Apply and verify every field:

```bash
kubectl apply -f cron.yaml
kubectl -n q05-ns get cronjob q05-cron -o yaml | grep -E 'schedule|concurrencyPolicy|HistoryLimit'
```
