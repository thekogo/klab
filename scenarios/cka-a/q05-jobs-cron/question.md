# Question 5 — Batch Processing Night Shift

The data team on **cluster1** needs a one-off batch job and a recurring
maintenance tick, isolated from the rest of the platform.

All resources in this question use the namespace `q05-ns` (already created) and
`cluster1` unless stated differently.

1. Create a Job `q05-job` in namespace `q05-ns` using image `busybox:1.36`
   that runs the command `echo q05-job-done` and completes. It must produce
   `8` successful completions with `2` pods running in parallel, and pods
   must never be restarted on failure.
2. Create a CronJob `q05-cron` in namespace `q05-ns` using image
   `busybox:1.36` that runs `echo q05-cron-tick` on the schedule
   `*/11 * * * *`. Concurrent runs must be forbidden (`Forbid`), and it must
   keep at most `2` successful and `2` failed finished jobs in its history.
