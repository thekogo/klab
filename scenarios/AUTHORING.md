# Scenario authoring contract (q00-template)

Each question lives in `scenarios/cka-a/qNN-slug/` with exactly these files:

- `meta`        — two lines: `domain: <name>` and `context: cluster1|cluster2`
- `question.md` — the exam task, written in CKA exam style: short story, numbered
                  sub-tasks (1, 2, 3...), no hints. Include namespace/context and
                  any file paths the solver needs.
- `setup.sh`    — bash, sourced with `lib/common.sh` available: use `k1`/`k2`
  (kubectl per context), `ksshx <node> <cmd...>` for node access. MUST be
  idempotent (re-runnable by `klab reset`) and MUST clean up its own resources
  first (delete ns/resources by name) so reruns converge. No output needed.
- `verify.sh`   — bash, same helpers available, `$QID` is set. Use ONLY:
    check "<subtask description>" <cmd...>
    check_eq "<desc>" "<expected>" <cmd...>
    check_contains "<desc>" "<needle>" <cmd...>
  One check per numbered sub-task in question.md, same order. verify.sh must
  exit 0 regardless of pass/fail, and print nothing except check lines.
- `solution.md` — step-by-step official solution with exact commands and short
  explanations. Written for someone who got it wrong, not for a grader.

Rules:
- All resources are named with the question prefix (e.g. `q04-`) or live in a
  namespace `<slug-ns>` created by setup.sh. Never touch other questions'
  resources or shared namespaces (default/kube-system) except documented addons.
- Cluster2 questions: meta `context: cluster2`, use `k2`.
- 3–5 subtasks per question. Subtasks should be verifiable with kubectl/JSONPath
  or node commands (ksshx), never by timing or human judgement.
- Don't require helm unless the setup installs it in-cluster (it is NOT
  installed; use `kubectl apply` equivalents or raw manifests).
- PersistentVolumes: use `storageclass: standard` (kind local-path) or
  manual hostPath PVs with `ksshx mkdir -p /tmp/...` on the right node.
- Ingress/Gateway API: ask only for resource creation (verified by manifest
  fields), NOT live traffic — no ingress controller is installed.
- NetworkPolicy questions: verified by resource fields AND (cluster1 only)
  live connectivity probes with `-f`-less `kubectl run --rm -i --restart=Never`
  curl pods, because cluster1 runs Calico (kindnet disabled), which enforces
  NetworkPolicy. cluster2 still uses kindnet: do not rely on enforcement there.
