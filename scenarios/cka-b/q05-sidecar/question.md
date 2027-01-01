# Question 5 — Sidecar and Init Containers

The deployment `b05-app` in namespace `b05-ns` on **cluster1** writes its log to
the file `/var/log/app/app.log` inside the container, so `kubectl logs` shows
nothing. Extend the existing deployment; do not change the image or command of
its container `app`.

1. Add an `emptyDir` volume named `logs` and mount it at `/var/log/app` in the
   container `app`.
2. Add an init container `prepare` (image `busybox:1.36`) that mounts the same
   volume and writes the line `prepared by init` to `/var/log/app/app.log`
   before the application starts.
3. Add a native sidecar container `log-shipper` (image `busybox:1.36`) that
   mounts the same volume and runs `tail -n +1 -F /var/log/app/app.log`.
   It must start after `prepare` has completed and before `app`, and keep
   running for the lifetime of the pod.
4. The rollout must complete, and `kubectl logs` for the container
   `log-shipper` must show the application's log.
