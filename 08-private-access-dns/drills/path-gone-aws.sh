#!/usr/bin/env bash
# Drill B on AWS: the S3 gateway endpoint is detached from the private route table.
# DNS looks exactly the same, but the route to S3 is gone.
CLOUD=aws
DRILL=path-gone
# shellcheck source=lib.sh
. "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

REGION="$(tfo region)"
EP="$(tfo s3_endpoint_id)"
RT="$(tfo private_route_table_id)"

attached() {
  aws ec2 describe-vpc-endpoints --region "$REGION" --vpc-endpoint-ids "$EP" \
    --query 'VpcEndpoints[0].RouteTableIds' --output text | grep -q "$RT"
}

drill_break() {
  if attached; then
    aws ec2 modify-vpc-endpoint --region "$REGION" --vpc-endpoint-id "$EP" --remove-route-table-ids "$RT" >/dev/null || return 1
  fi
  wait_probe aws client data-read timeout 240 || { log "S3 reads never started timing out"; return 1; }
}

drill_diagnose() {
  {
    echo "# Routes in the private route table (a working gateway endpoint adds a prefix-list route)"
    aws ec2 describe-route-tables --region "$REGION" --route-table-ids "$RT" --query 'RouteTables[0].Routes' --output json
    echo "# What the private host resolves the S3 name to (unchanged: gateway endpoints do not touch DNS)"
    resolve_on client "s3.$REGION.amazonaws.com"
  } >"$DIAG" 2>&1
  ! grep -q '"DestinationPrefixListId"' "$DIAG"
}

drill_restore() {
  if ! attached; then
    aws ec2 modify-vpc-endpoint --region "$REGION" --vpc-endpoint-id "$EP" --add-route-table-ids "$RT" >/dev/null || return 1
  fi
  wait_probe aws client data-read ok 240
}

drill_main "$@"
