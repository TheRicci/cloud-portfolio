#!/usr/bin/env bash
# Case 10: the namespace refuses a privileged pod running as root.
# shellcheck source=../lib.sh
. "$(dirname "${BASH_SOURCE[0]}")/../lib.sh"

dir="$(dirname "${BASH_SOURCE[0]}")/../fixtures"
out="$(k apply -f "$dir/privileged-pod.yaml" 2>&1)"
rc=$?
if [[ "$rc" == 0 ]]; then
  k delete pod should-be-refused --ignore-not-found --wait=false >/dev/null 2>&1
  fail "the privileged pod was admitted"
fi
obs refusal_message "$(tr '\n' ' ' <<<"$out" | cut -c 1-300)"
grep -qi 'PodSecurity' <<<"$out" || fail "the pod was refused, but not by the Pod Security rules: $out"
pass "the privileged pod was refused by the Pod Security rules"
