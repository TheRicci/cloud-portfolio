#!/usr/bin/env bash
# Case 1: the nodes and the system pods are ready.
# shellcheck source=../lib.sh
. "$(dirname "${BASH_SOURCE[0]}")/../lib.sh"

nodes_ready() {
  local n
  n="$(kc get nodes -o json | jq '[.items[] | select(any(.status.conditions[]; .type == "Ready" and .status == "True"))] | length')"
  [[ "$n" == "$EXPECTED_NODES" ]]
}

system_pods_ready() {
  local total bad
  total="$(kc -n kube-system get pods -o json | jq '.items | length')"
  bad="$(kc -n kube-system get pods -o json | jq '[.items[]
    | select(.status.phase != "Succeeded")
    | select(((.status.containerStatuses // []) | length == 0) or any(.status.containerStatuses[]; (.ready | not)))] | length')"
  [[ "$total" -gt 0 && "$bad" == "0" ]]
}

obs cloud "$(cloud_name)"
obs kubernetes_version "$(kc version -o json | jq -r '.serverVersion.gitVersion')"

t="$(now)"
wait_until "$TIMEOUT_NODES" 5 nodes_ready || fail "expected $EXPECTED_NODES Ready nodes within ${TIMEOUT_NODES}s"
obs nodes_ready_seconds "$(($(now) - t))"
obs node_type "$(kc get nodes -o jsonpath='{.items[0].metadata.labels.node\.kubernetes\.io/instance-type}')"
obs node_os_image "$(kc get nodes -o jsonpath='{.items[0].status.nodeInfo.osImage}')"
pass "$EXPECTED_NODES nodes Ready"

t="$(now)"
wait_until "$TIMEOUT_SYSTEM_PODS" 5 system_pods_ready || fail "system pods not all ready within ${TIMEOUT_SYSTEM_PODS}s"
obs system_pods_ready_seconds "$(($(now) - t))"
obs system_pod_count "$(kc -n kube-system get pods --no-headers | grep -c .)"
pass "all system pods ready"
