#!/usr/bin/env bash
# q12 verify — one check per numbered subtask in question.md
_here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_here/../../../lib/common.sh"

# 1. livenessProbe now targets port 80
check "1. livenessProbe of q12-pod targets port 80" \
  bash -c 'k1 -n q12-ns get pod q12-pod -o json | jq -e '\''.spec.containers[0].livenessProbe.httpGet.port == 80'\'''

# 2. restarts stopped: after a settled wait, restart count stays low and pod is Running
check "2. Restarts of q12-pod have stopped (restartCount < 3 after 30s, Running)" \
  bash -c 'sleep 30; k1 -n q12-ns get pod q12-pod -o json | jq -e '\''.status.phase == "Running" and .status.containerStatuses[0].restartCount != null and .status.containerStatuses[0].restartCount < 3'\'''

# 3. no probe failures for the CURRENT pod instance, and none in the last 90s
check "3. Pod q12-pod Running, no recent probe-failure (Unhealthy/Killing) events" \
  bash -c 'uid=$(k1 -n q12-ns get pod q12-pod -o jsonpath="{.metadata.uid}"); [ -n "$uid" ] || exit 1; now=$(date +%s); bad=$(k1 -n q12-ns get events --field-selector involvedObject.uid="$uid" -o json | jq -r --argjson now "$now" '\''.items | map(select((.reason == "Unhealthy" or .reason == "Killing") and ((($now - (.lastTimestamp // .eventTime // "1970-01-01T00:00:00Z" | fromdate)) < 90)))) | length'\''); [ "$bad" = "0" ]'''
