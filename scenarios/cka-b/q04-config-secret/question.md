# Question 4 — Application Configuration

An app in namespace `b04-ns` on **cluster1** has to be configured through
ConfigMaps and Secrets. A configuration file is on your local machine at
`/tmp/klab-b04/app.properties`.

1. Create a ConfigMap `b04-config` with the key `APP_MODE` set to `production`
   and the key `app.properties` containing the content of
   `/tmp/klab-b04/app.properties`.
2. Create a generic Secret `b04-secret` with `DB_USER=klab` and
   `DB_PASSWORD=S3cure-b04!`.
3. Create a pod `b04-app` with image `busybox:1.36` and command `sleep 3600`:
   - environment variable `APP_MODE` comes from the ConfigMap `b04-config`
   - environment variable `DB_PASSWORD` comes from the Secret `b04-secret`
   - only the key `app.properties` is mounted, as `/etc/app/app.properties`
   - the whole Secret is mounted read-only at `/etc/db` with file mode `0400`
4. The deployment `b04-web` reads the environment variable `FEATURE_X` from the
   immutable ConfigMap `b04-flags`. Change `FEATURE_X` to `on`. The ConfigMap
   must keep its name and stay immutable, and the running pods of `b04-web`
   must see the new value. A short downtime of `b04-web` is acceptable.
