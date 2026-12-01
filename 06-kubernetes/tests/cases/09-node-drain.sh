#!/usr/bin/env bash
# Case 9: draining one node leaves the service up (two replicas on two nodes, plus the disruption budget).
# shellcheck source=../lib.sh
. "$(dirname "${BASH_SOURCE[0]}")/../lib.sh"

log_file="$(mktemp)"
node=""
cleanup() {
  stop_load
  [[ -n "$node" ]] && kc uncordon "$node" >/dev/null 2>&1
  rm -f "$log_file"
}
trap cleanup EXIT

all_replicas_ready || fail "expected $EXPECTED_REPLICAS ready replicas before the drain"
node="$(k get pods -l "$APP_LABEL" -o jsonpath='{.items[0].spec.nodeName}')"
[[ -n "$node" ]] || fail "could not pick a node to drain"
start_load "$log_file"
sleep 3

t="$(now)"
if ! kc drain "$node" --ignore-daemonsets --delete-emptydir-data --timeout="${TIMEOUT_DRAIN}s" >/dev/null 2>&1; then
  fail "drain did not finish within ${TIMEOUT_DRAIN}s"
fi
obs drain_seconds "$(($(now) - t))"
pass "node drained"

sleep 5
obs ready_replicas_while_drained "$(ready_replicas)"
obs pending_pods_while_drained "$(k get pods -l "$APP_LABEL" --field-selector=status.phase=Pending --no-headers | grep -c .)"
answers "$V2_TEXT" || fail "the service stopped answering while the node was drained"

kc uncordon "$node" >/dev/null || fail "could not uncordon the node"
node=""
t="$(now)"
wait_until "$TIMEOUT_POD" 3 all_replicas_ready || fail "replicas not ready again within ${TIMEOUT_POD}s of the uncordon"
obs recovery_seconds "$(($(now) - t))"
stop_load

total="$(load_total "$log_file")"
failed="$(load_failed "$log_file")"
obs requests_during_drain "$total"
obs requests_failed "$failed"
[[ "$failed" -le "$MAX_FAILED" ]] || fail "$failed requests failed during the drain (allowed $MAX_FAILED)"
[[ "$(distinct_nodes)" == "$EXPECTED_NODES" ]] || fail "pods are not spread across $EXPECTED_NODES nodes after recovery"
pass "service stayed up through the drain ($failed failed of $total requests) and the pods are back on both nodes"
