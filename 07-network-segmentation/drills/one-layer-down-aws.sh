#!/usr/bin/env bash
# Drill B on AWS, the return-traffic trap: a custom network ACL on the data subnet allows the requests
# in but not the replies out. Network ACLs are stateless. SSH from the web host keeps working.
CLOUD=aws
DRILL=one-layer-down
# shellcheck source=lib.sh
. "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

VPC="$(tfo vpc_id)"
DB_SUBNET="$(tfo db_subnet_id)"
WEB_CIDR="$(tfo web_subnet_cidr)"
APP_CIDR="$(tfo app_subnet_cidr)"

custom_nacl() {
  local id
  id="$(aws ec2 describe-network-acls --region "$REGION" \
    --filters "Name=vpc-id,Values=$VPC" "Name=tag:drill,Values=$DRILL" \
    --query 'NetworkAcls[0].NetworkAclId' --output text)"
  [[ "$id" == None ]] || echo "$id"
}

drill_break() {
  local nacl assoc
  if [[ -z "$(custom_nacl)" ]]; then
    nacl="$(aws ec2 create-network-acl --region "$REGION" --vpc-id "$VPC" \
      --tag-specifications "ResourceType=network-acl,Tags=[{Key=project,Value=net-lab},{Key=drill,Value=$DRILL}]" \
      --query NetworkAcl.NetworkAclId --output text)" || return 1
    touched "network-acl $nacl"
    aws ec2 create-network-acl-entry --region "$REGION" --network-acl-id "$nacl" --ingress --rule-number 100 \
      --protocol tcp --port-range From=22,To=22 --cidr-block "$WEB_CIDR" --rule-action allow || return 1
    aws ec2 create-network-acl-entry --region "$REGION" --network-acl-id "$nacl" --ingress --rule-number 110 \
      --protocol tcp --port-range From=5432,To=5432 --cidr-block "$APP_CIDR" --rule-action allow || return 1
    # Replies may go to the web subnet only. Nothing allows replies to the app subnet.
    aws ec2 create-network-acl-entry --region "$REGION" --network-acl-id "$nacl" --egress --rule-number 100 \
      --protocol tcp --port-range From=1024,To=65535 --cidr-block "$WEB_CIDR" --rule-action allow || return 1
    assoc="$(aws ec2 describe-network-acls --region "$REGION" --filters "Name=association.subnet-id,Values=$DB_SUBNET" \
      --query 'NetworkAcls[0].Associations[].[SubnetId,NetworkAclAssociationId]' --output text |
      awk -v s="$DB_SUBNET" '$1 == s {print $2}')"
    [[ -n "$assoc" ]] || return 1
    aws ec2 replace-network-acl-association --region "$REGION" --association-id "$assoc" --network-acl-id "$nacl" >/dev/null || return 1
  fi
  wait_row app db 5432 timeout 120 || { log "app to db 5432 never started timing out"; return 1; }
}

drill_diagnose() {
  local acls tmp
  acls="$(aws ec2 describe-network-acls --region "$REGION" --filters "Name=association.subnet-id,Values=$DB_SUBNET" --output json)"
  tmp="$(mktemp)"
  {
    if ra_enabled; then
      echo "# Reachability Analyzer: app network interface to data network interface, TCP 5432"
      echo "# It may say the path is found, because it can miss the missing return rule (verify). Read the ACL below."
      ra_run "$(tfo app_eni_id)" "$(tfo db_eni_id)" 5432 "$tmp" && cat "$tmp"
      echo
    else
      echo "# Reachability Analyzer is off. Free read of the network ACL instead."
    fi
    echo "# Network ACL on the data subnet"
    echo "$acls"
  } >"$DIAG" 2>&1
  rm -f "$tmp"
  # The cause: the subnet has a custom ACL, and no outbound allow covers the app subnet (replies) at all.
  if echo "$acls" | jq -e --arg app "$APP_CIDR" '
      .NetworkAcls[0].IsDefault == false and
      ([.NetworkAcls[0].Entries[] | select(.Egress == true and .RuleAction == "allow" and (.CidrBlock == $app or .CidrBlock == "0.0.0.0/0"))] | length == 0)' >/dev/null; then
    echo "VERDICT: the custom network ACL on the data subnet has no outbound allow towards $APP_CIDR, so replies to the app tier are dropped" >>"$DIAG"
  else
    echo "VERDICT: the expected cause was not found" >>"$DIAG"
    return 1
  fi
}

drill_restore() {
  local nacl default assoc
  nacl="$(custom_nacl)"
  if [[ -n "$nacl" ]]; then
    default="$(aws ec2 describe-network-acls --region "$REGION" --filters "Name=vpc-id,Values=$VPC" "Name=default,Values=true" \
      --query 'NetworkAcls[0].NetworkAclId' --output text)"
    for assoc in $(aws ec2 describe-network-acls --region "$REGION" --network-acl-ids "$nacl" \
      --query 'NetworkAcls[0].Associations[].NetworkAclAssociationId' --output text); do
      aws ec2 replace-network-acl-association --region "$REGION" --association-id "$assoc" --network-acl-id "$default" >/dev/null || return 1
    done
    aws ec2 delete-network-acl --region "$REGION" --network-acl-id "$nacl" || return 1
  fi
  wait_row app db 5432 open 120
}

drill_main "$@"
