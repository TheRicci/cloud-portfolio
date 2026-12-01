#!/usr/bin/env bash
# Case 4: real traffic reaches the pods through the load balancer, from this machine.
# shellcheck source=../lib.sh
. "$(dirname "${BASH_SOURCE[0]}")/../lib.sh"

t="$(now)"
wait_until "$TIMEOUT_LB_SERVING" 5 answers "$V1_TEXT" \
  || fail "no '$V1_TEXT' answer through the load balancer within ${TIMEOUT_LB_SERVING}s"
obs seconds_to_first_answer "$(($(now) - t))"
pass "first answer received"

# Give multi-AZ load balancer backends a moment to all become InService before the 20-request burst.
steady_answers() {
  answers "$V1_TEXT" && answers "$V1_TEXT" && answers "$V1_TEXT"
}
wait_until 60 2 steady_answers || true

addr="$(lb_address)"
bad=0
tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT
for _ in $(seq 1 20); do
  code="$(curl -s -o "$tmp" -w '%{http_code}' --max-time 5 "http://$addr/")"
  text="$(tr -d '\r\n' <"$tmp")"
  if [[ "$code" != 200 || "$text" != "$V1_TEXT" ]]; then
    bad=$((bad + 1))
  fi
  sleep 0.2
done
obs requests_sent 20
obs requests_wrong "$bad"
[[ "$bad" == 0 ]] || fail "$bad of 20 requests returned the wrong status or body"
pass "20 of 20 requests returned 200 and '$V1_TEXT'"
