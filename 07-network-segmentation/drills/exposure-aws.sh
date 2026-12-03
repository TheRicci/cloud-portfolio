#!/usr/bin/env bash
# Drill C on AWS, accidental exposure: an Elastic IP on the data host, a route to the internet gateway
# on the private route table, and 5432 allowed from your /32. Without the route the address is useless.
CLOUD=aws
DRILL=exposure
# shellcheck source=lib.sh
. "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

DB_SG="$(tfo db_sg_id)"
RT="$(tfo db_route_table_id)"
IGW="$(tfo internet_gateway_id)"
DESC=net-lab-drill-exposure

rule_ids() {
  aws ec2 describe-security-group-rules --region "$REGION" --filters "Name=group-id,Values=$DB_SG" \
    --query "SecurityGroupRules[?Description=='$DESC'].SecurityGroupRuleId" --output text
}

# drill_eip: prints "<allocation id> <public ip> <association id or ->" of the drill's address, if any
drill_eip() {
  aws ec2 describe-addresses --region "$REGION" --filters "Name=tag:drill,Values=$DRILL" \
    --query 'Addresses[0].[AllocationId,PublicIp,AssociationId]' --output text | awk '$1 != "None" {print $1, $2, ($3 == "None" ? "-" : $3)}'
}

has_default_route() {
  aws ec2 describe-route-tables --region "$REGION" --route-table-ids "$RT" \
    --query 'RouteTables[0].Routes[].DestinationCidrBlock' --output text | tr '\t' '\n' | grep -qx '0.0.0.0/0'
}

drill_break() {
  local eip alloc ip perms id
  eip="$(drill_eip)"
  if [[ -z "$eip" ]]; then
    read -r alloc ip < <(aws ec2 allocate-address --region "$REGION" --domain vpc \
      --tag-specifications "ResourceType=elastic-ip,Tags=[{Key=project,Value=net-lab},{Key=drill,Value=$DRILL}]" \
      --query '[AllocationId,PublicIp]' --output text | tr -d '\r') || return 1
    touched "elastic-ip $alloc $ip"
    aws ec2 associate-address --region "$REGION" --allocation-id "$alloc" --instance-id "$(tfo db_instance_id)" >/dev/null || return 1
  else
    read -r alloc ip _ <<<"$eip"
  fi
  if ! has_default_route; then
    aws ec2 create-route --region "$REGION" --route-table-id "$RT" --destination-cidr-block 0.0.0.0/0 --gateway-id "$IGW" >/dev/null || return 1
    touched "route 0.0.0.0/0 on $RT"
  fi
  if [[ -z "$(rule_ids)" ]]; then
    perms="$(jq -n --arg c "$MY_IP/32" --arg d "$DESC" \
      '[{IpProtocol: "tcp", FromPort: 5432, ToPort: 5432, IpRanges: [{CidrIp: $c, Description: $d}]}]')"
    id="$(aws ec2 authorize-security-group-ingress --region "$REGION" --group-id "$DB_SG" --ip-permissions "$perms" \
      --query 'SecurityGroupRules[].SecurityGroupRuleId' --output text)" || return 1
    touched "security-group-rule $id on $DB_SG"
  fi
  wait_outside "$ip" 5432 open 120 || { log "the data host's public address ($ip) never answered on 5432 (got: $(outside "$ip" 5432))"; return 1; }
}

drill_diagnose() {
  local eip ip rules tmp outcome
  eip="$(drill_eip)"
  read -r _ ip _ <<<"$eip"
  rules="$(aws ec2 describe-security-group-rules --region "$REGION" --filters "Name=group-id,Values=$DB_SG" --output json)"
  outcome="$(outside "${ip:-0.0.0.0}" 5432)"
  tmp="$(mktemp)"
  {
    if ra_enabled; then
      echo "# Reachability Analyzer: internet gateway to the data network interface, TCP 5432 from $MY_IP. A path found means exposed."
      ra_run "$IGW" "$(tfo db_eni_id)" 5432 "$tmp" "$MY_IP" && cat "$tmp"
      echo
    else
      echo "# Reachability Analyzer is off. Free reads instead."
    fi
    echo "# Elastic IP of the drill: ${ip:-none}"
    echo "# Outside probe from your machine to ${ip:-none}:5432 returned: $outcome"
    echo "# Rules on the data security group"
    echo "$rules"
  } >"$DIAG" 2>&1
  rm -f "$tmp"
  if [[ "$outcome" == open ]] && echo "$rules" | jq -e --arg d "$DESC" --arg c "$MY_IP/32" \
    '.SecurityGroupRules[] | select(.Description == $d and .CidrIpv4 == $c and .FromPort == 5432)' >/dev/null; then
    echo "VERDICT: the data host has a public address and the rule $DESC allows 5432 from $MY_IP/32; the outside probe is open" >>"$DIAG"
    ra_enabled || return 0
    [[ "${RA_FOUND:-unknown}" == true ]]
  else
    echo "VERDICT: the expected cause was not found" >>"$DIAG"
    return 1
  fi
}

drill_restore() {
  local id eip alloc ip assoc
  for id in $(rule_ids); do
    aws ec2 revoke-security-group-ingress --region "$REGION" --group-id "$DB_SG" --security-group-rule-ids "$id" >/dev/null || return 1
  done
  if has_default_route; then
    aws ec2 delete-route --region "$REGION" --route-table-id "$RT" --destination-cidr-block 0.0.0.0/0 || return 1
  fi
  eip="$(drill_eip)"
  if [[ -n "$eip" ]]; then
    read -r alloc ip assoc <<<"$eip"
    if [[ "$assoc" != - ]]; then
      aws ec2 disassociate-address --region "$REGION" --association-id "$assoc" || return 1
    fi
    aws ec2 release-address --region "$REGION" --allocation-id "$alloc" || return 1
  fi
  wait_row db internet 443 timeout 120
}

drill_main "$@"
