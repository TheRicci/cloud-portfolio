#!/usr/bin/env bash
# Case 6: change v1 to v2 while requests keep flowing. No request may fail.
# shellcheck source=../lib.sh
. "$(dirname "${BASH_SOURCE[0]}")/../lib.sh"

log_file="$(mktemp)"
trap 'stop_load; rm -f "$log_file"' EXIT

answers "$V1_TEXT" || fail "expected the workload to answer '$V1_TEXT' before the update"
start_load "$log_file"
sleep 3

t="$(now)"
k patch deployment "$DEPLOYMENT" --type=json \
  -p "[{\"op\":\"replace\",\"path\":\"/spec/template/spec/containers/0/args/0\",\"value\":\"-text=$V2_TEXT\"}]" >/dev/null \
  || fail "could not start the update"
k rollout status "deployment/$DEPLOYMENT" --timeout="${TIMEOUT_UPDATE}s" >/dev/null 2>&1 \
  || fail "update did not finish within ${TIMEOUT_UPDATE}s"
obs update_seconds "$(($(now) - t))"
sleep 5
has_min_requests() { [[ "$(load_total "$log_file")" -ge 20 ]]; }
wait_until 30 1 has_min_requests || true
stop_load

total="$(load_total "$log_file")"
failed="$(load_failed "$log_file")"
obs requests_during_update "$total"
obs requests_failed "$failed"
[[ "$total" -ge 20 ]] || fail "load loop sent only $total requests; the measurement is not meaningful"
[[ "$failed" -le "$MAX_FAILED" ]] || fail "$failed requests failed during the update (allowed $MAX_FAILED)"
wait_until 60 3 answers "$V2_TEXT" || fail "final answer is not '$V2_TEXT'"
pass "update to $V2_TEXT finished with $failed failed requests out of $total"
