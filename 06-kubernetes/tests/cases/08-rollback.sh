#!/usr/bin/env bash
# Case 8: kubectl rollout undo brings the last good version back.
# shellcheck source=../lib.sh
. "$(dirname "${BASH_SOURCE[0]}")/../lib.sh"

image="$(k get deployment "$DEPLOYMENT" -o jsonpath='{.spec.template.spec.containers[0].image}')"
[[ "$image" == "$BAD_IMAGE" ]] || fail "expected the bad release to be in place (case 7), found image '$image'"

t="$(now)"
k rollout undo "deployment/$DEPLOYMENT" >/dev/null || fail "rollout undo failed"
k rollout status "deployment/$DEPLOYMENT" --timeout="${TIMEOUT_ROLLOUT}s" >/dev/null 2>&1 \
  || fail "rollback did not finish within ${TIMEOUT_ROLLOUT}s"
obs rollback_seconds "$(($(now) - t))"
obs revision_after_rollback "$(k get deployment "$DEPLOYMENT" -o jsonpath='{.metadata.annotations.deployment\.kubernetes\.io/revision}')"

image="$(k get deployment "$DEPLOYMENT" -o jsonpath='{.spec.template.spec.containers[0].image}')"
[[ "$image" != "$BAD_IMAGE" ]] || fail "the bad image is still in the Deployment"
wait_until 60 3 answers "$V2_TEXT" || fail "after the rollback the workload does not answer '$V2_TEXT'"
all_replicas_ready || fail "expected $EXPECTED_REPLICAS ready replicas after the rollback"
pass "rolled back, answering '$V2_TEXT' with $EXPECTED_REPLICAS ready replicas"
