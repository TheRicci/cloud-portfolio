#!/usr/bin/env bash
# Case 2: the v1 Deployment finishes rolling out, with one pod on each node.
# shellcheck source=../lib.sh
. "$(dirname "${BASH_SOURCE[0]}")/../lib.sh"

t="$(now)"
k rollout status "deployment/$DEPLOYMENT" --timeout="${TIMEOUT_ROLLOUT}s" >/dev/null 2>&1 \
  || fail "Deployment did not finish rolling out within ${TIMEOUT_ROLLOUT}s"
obs rollout_seconds "$(($(now) - t))"
pass "rollout complete"

all_replicas_ready || fail "expected $EXPECTED_REPLICAS ready replicas, got '$(ready_replicas)'"
nodes="$(distinct_nodes)"
obs pods_on_distinct_nodes "$nodes"
[[ "$nodes" == "$EXPECTED_NODES" ]] || fail "pods are on $nodes node(s), expected $EXPECTED_NODES"
pass "$EXPECTED_REPLICAS pods ready, each on its own node"
