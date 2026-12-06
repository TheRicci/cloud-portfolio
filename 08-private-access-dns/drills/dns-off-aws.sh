#!/usr/bin/env bash
# Drill A on AWS: private DNS is switched off on the interface endpoint.
# The endpoint itself is fine. The name just stops pointing at it.
CLOUD=aws
DRILL=dns-off
# shellcheck source=lib.sh
. "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

REGION="$(tfo region)"
EP="$(tfo sts_endpoint_id)"

drill_break() {
  aws ec2 modify-vpc-endpoint --region "$REGION" --vpc-endpoint-id "$EP" --no-private-dns-enabled >/dev/null || return 1
  wait_probe aws client dns-private-service public 240 || { log "the name never changed to a public answer"; return 1; }
}

drill_diagnose() {
  {
    echo "# Is private DNS enabled on the endpoint?"
    aws ec2 describe-vpc-endpoints --region "$REGION" --vpc-endpoint-ids "$EP" \
      --query 'VpcEndpoints[0].{PrivateDnsEnabled:PrivateDnsEnabled,State:State}' --output json
    echo "# What the private host resolves the service name to"
    resolve_on client "sts.$REGION.amazonaws.com"
  } >"$DIAG" 2>&1
  grep -q '"PrivateDnsEnabled": false' "$DIAG"
}

drill_restore() {
  aws ec2 modify-vpc-endpoint --region "$REGION" --vpc-endpoint-id "$EP" --private-dns-enabled >/dev/null || return 1
  wait_probe aws client dns-private-service private 240
}

drill_main "$@"
