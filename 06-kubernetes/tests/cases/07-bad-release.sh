#!/usr/bin/env bash
# Case 7: a release that cannot start stalls, and the old pods keep serving.
# shellcheck source=../lib.sh
. "$(dirname "${BASH_SOURCE[0]}")/../lib.sh"

log_file="$(mktemp)"
trap 'stop_load; rm -f "$log_file"' EXIT

pull_failing() {
  k get pods -l "$APP_LABEL" -o json \
    | jq -e '[.items[].status.containerStatuses[]?.state.waiting.reason // empty | select(. == "ErrImagePull" or . == "ImagePullBackOff")] | length > 0'
}

answers "$V2_TEXT" || fail "expected the workload to answer '$V2_TEXT' before the bad release"
start_load "$log_file"
sleep 2

k set image "deployment/$DEPLOYMENT" "$CONTAINER=$BAD_IMAGE" >/dev/null || fail "could not start the bad release"
wait_until "$TIMEOUT_BAD_PULL" 3 pull_failing || fail "no pod reported an image pull error within ${TIMEOUT_BAD_PULL}s"
pass "the new pod cannot pull its image"

if k rollout status "deployment/$DEPLOYMENT" --timeout=20s >/dev/null 2>&1; then
  fail "the rollout completed even though the image does not exist"
fi
pass "the rollout is stalled, as it should be"

ready="$(ready_replicas)"
obs ready_replicas_during_bad_release "${ready:-0}"
[[ "${ready:-0}" -ge "$EXPECTED_REPLICAS" ]] || fail "only ${ready:-0} replicas ready during the bad release"
sleep 5
stop_load

total="$(load_total "$log_file")"
failed="$(load_failed "$log_file")"
obs requests_during_bad_release "$total"
obs requests_failed "$failed"
[[ "$failed" -le "$MAX_FAILED" ]] || fail "$failed requests failed while the bad release was stalled (allowed $MAX_FAILED)"
answers "$V2_TEXT" || fail "the old version stopped answering '$V2_TEXT'"
pass "old pods kept serving '$V2_TEXT' with $failed failed requests out of $total"
