#!/usr/bin/env bash
# Case 5: a pod inside the cluster reaches the Service by its DNS name.
# The pod follows the namespace's security rules, so this also shows a compliant pod is admitted.
# shellcheck source=../lib.sh
. "$(dirname "${BASH_SOURCE[0]}")/../lib.sh"

dir="$(dirname "${BASH_SOURCE[0]}")/../fixtures"
url="http://$SERVICE.$NAMESPACE.svc.cluster.local/"
manifest="$(mktemp)"
trap 'k delete pod dns-check --ignore-not-found --wait=false >/dev/null 2>&1; rm -f "$manifest"' EXIT

sed -e "s#__IMAGE__#$DNS_CHECK_IMAGE#" -e "s#__URL__#$url#" "$dir/dns-check-pod.yaml" >"$manifest"
k delete pod dns-check --ignore-not-found >/dev/null 2>&1
k apply -f "$manifest" >/dev/null || fail "the namespace refused the check pod"

finished() {
  [[ "$(k get pod dns-check -o jsonpath='{.status.phase}' 2>/dev/null)" =~ ^(Succeeded|Failed)$ ]]
}
wait_until "$TIMEOUT_POD" 3 finished || fail "check pod did not finish within ${TIMEOUT_POD}s"

phase="$(k get pod dns-check -o jsonpath='{.status.phase}')"
answer="$(k logs dns-check 2>/dev/null | tr -d '\r\n')"
obs answer_inside_cluster "$answer"
[[ "$phase" == Succeeded ]] || fail "check pod ended as $phase"
[[ "$answer" == "$V1_TEXT" ]] || fail "expected '$V1_TEXT' from $url, got '$answer'"
pass "$url answered '$V1_TEXT' from inside the cluster"
