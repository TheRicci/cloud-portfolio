#!/usr/bin/env bash
# Drill C on AWS: the endpoint's security group stops accepting HTTPS.
# DNS still returns the right private address, but nothing answers there.
CLOUD=aws
DRILL=firewall
# shellcheck source=lib.sh
. "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

REGION="$(tfo region)"
SG="$(tfo endpoint_security_group_id)"
VPC_CIDR="$(tfo vpc_cidr)"

rule_ids() {
  # shellcheck disable=SC2016  # the backticks are JMESPath literals, not shell
  aws ec2 describe-security-group-rules --region "$REGION" --filters "Name=group-id,Values=$SG" \
    --query 'SecurityGroupRules[?IsEgress==`false` && FromPort==`443`].SecurityGroupRuleId' --output text
}

has_rule() {
  [[ -n "$(rule_ids)" ]]
}

drill_break() {
  local ids
  ids="$(rule_ids)"
  if [[ -n "$ids" ]]; then
    # shellcheck disable=SC2086  # word splitting is intentional for multiple rule IDs
    aws ec2 revoke-security-group-ingress --region "$REGION" --group-id "$SG" --security-group-rule-ids $ids >/dev/null || return 1
  fi
  wait_probe aws client service-call timeout 240 || { log "STS calls never started timing out"; return 1; }
}

drill_diagnose() {
  {
    echo "# Inbound rules on the endpoint security group"
    # shellcheck disable=SC2016  # the backticks are JMESPath literals, not shell
    aws ec2 describe-security-group-rules --region "$REGION" --filters "Name=group-id,Values=$SG" \
      --query 'SecurityGroupRules[?IsEgress==`false`]' --output json
    echo "# What the private host resolves the service name to (still the private address)"
    resolve_on client "sts.$REGION.amazonaws.com"
  } >"$DIAG" 2>&1
  ! grep -q '"FromPort": 443' "$DIAG"
}

drill_restore() {
  if ! has_rule; then
    aws ec2 authorize-security-group-ingress --region "$REGION" --group-id "$SG" \
      --protocol tcp --port 443 --cidr "$VPC_CIDR" >/dev/null || return 1
  fi
  wait_probe aws client service-call ok 240
}

drill_main "$@"
