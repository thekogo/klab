#!/usr/bin/env bash
# q05 verify — one check per numbered subtask in question.md
_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_here/../../../lib/common.sh"
NS=q05-ns

# 1. Job
check "1. Job q05-job reached 8/8 successful completions" \
  bash -c 'k1 -n q05-ns get job q05-job -o json | jq -e '\''.status.succeeded == 8 and .spec.completions == 8'\'''
check "1. Job q05-job parallelism is 2" \
  bash -c 'k1 -n q05-ns get job q05-job -o json | jq -e '\''.spec.parallelism == 2'\'''
check "1. Job q05-job uses busybox:1.36 with restartPolicy Never" \
  bash -c 'k1 -n q05-ns get job q05-job -o json | jq -e '\''.spec.template.spec.containers[0].image == "busybox:1.36" and .spec.template.spec.restartPolicy == "Never"'\'''
check "1. Job q05-job runs `echo q05-job-done`" \
  bash -c 'k1 -n q05-ns get job q05-job -o json | jq -e '\''.spec.template.spec.containers[0].command == ["echo","q05-job-done"]'\'''
check "1. Job q05-job pod output contains q05-job-done" \
  bash -c 'k1 -n q05-ns logs job/q05-job | grep -q q05-job-done'

# 2. CronJob
check_eq "2. CronJob q05-cron schedule is exactly */11 * * * *" \
  "*/11 * * * *" k1 -n q05-ns get cronjob q05-cron -o jsonpath='{.spec.schedule}'
check "2. CronJob q05-cron concurrencyPolicy Forbid, history limits 2/2" \
  bash -c 'k1 -n q05-ns get cronjob q05-cron -o json | jq -e '\''.spec.concurrencyPolicy == "Forbid" and .spec.successfulJobsHistoryLimit == 2 and .spec.failedJobsHistoryLimit == 2'\'''
check "2. CronJob q05-cron uses busybox:1.36 with restartPolicy Never" \
  bash -c 'k1 -n q05-ns get cronjob q05-cron -o json | jq -e '\''.spec.jobTemplate.spec.template.spec.containers[0].image == "busybox:1.36" and .spec.jobTemplate.spec.template.spec.restartPolicy == "Never"'\'''
check "2. CronJob q05-cron runs `echo q05-cron-tick`" \
  bash -c 'k1 -n q05-ns get cronjob q05-cron -o json | jq -e '\''.spec.jobTemplate.spec.template.spec.containers[0].command == ["echo","q05-cron-tick"]'\'''
