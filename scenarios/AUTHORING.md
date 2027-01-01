# Scenario authoring contract (q00-template)

Each question lives in `scenarios/<set>/qNN-slug/` with exactly these files:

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
- All resources are named with the question prefix (`q04-` in set cka-a, `b04-` in
  set cka-b) or live in a
  namespace `<slug-ns>` created by setup.sh. Never touch other questions'
  resources or shared namespaces (default/kube-system) except documented addons.
- Cluster2 questions: meta `context: cluster2`, use `k2`.
- 3–5 subtasks per question. Subtasks should be verifiable with kubectl/JSONPath
  or node commands (ksshx), never by timing or human judgement.
- Use `recreate_ns <k1|k2> <ns>` from `lib/common.sh` to reset a namespace.
- `check` also accepts shell functions; define one per check instead of nesting
  quotes in `bash -c` (see set cka-b).
- helm is optional on the user's machine: only use it in a question about Helm,
  with a chart that ships in the question folder (see cka-b q02).
- PersistentVolumes: use `storageclass: standard` (kind local-path) or
  manual hostPath PVs with `ksshx mkdir -p /tmp/...` on the right node.
- Ingress/Gateway API: ask only for resource creation (verified by manifest
  fields), NOT live traffic — no ingress controller is installed.
- NetworkPolicy questions: verified by resource fields AND (cluster1 only)
  live connectivity probes with `-f`-less `kubectl run --rm -i --restart=Never`
  curl pods, because cluster1 runs Calico (kindnet disabled), which enforces
  NetworkPolicy. cluster2 still uses kindnet: do not rely on enforcement there.
