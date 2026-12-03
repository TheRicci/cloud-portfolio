#!/usr/bin/env bash
# Drill A on AWS, the quick fix: the data security group accepts 5432 from the web security group.
CLOUD=aws
DRILL=quick-fix
# shellcheck source=lib.sh
. "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

DB_SG="$(tfo db_sg_id)"
WEB_SG="$(tfo web_sg_id)"
DESC=net-lab-drill-quick-fix

rule_ids() {
  aws ec2 describe-security-group-rules --region "$REGION" --filters "Name=group-id,Values=$DB_SG" \
    --query "SecurityGroupRules[?Description=='$DESC'].SecurityGroupRuleId" --output text
}

drill_break() {
  local perms id
  if [[ -z "$(rule_ids)" ]]; then
    perms="$(jq -n --arg sg "$WEB_SG" --arg d "$DESC" \
      '[{IpProtocol: "tcp", FromPort: 5432, ToPort: 5432, UserIdGroupPairs: [{GroupId: $sg, Description: $d}]}]')"
    id="$(aws ec2 authorize-security-group-ingress --region "$REGION" --group-id "$DB_SG" --ip-permissions "$perms" \
      --query 'SecurityGroupRules[].SecurityGroupRuleId' --output text)" || return 1
    touched "security-group-rule $id on $DB_SG"
  fi
  wait_row web db 5432 open 120 || { log "web to db 5432 never opened"; return 1; }
}

drill_diagnose() {
  local rules tmp
  rules="$(aws ec2 describe-security-group-rules --region "$REGION" --filters "Name=group-id,Values=$DB_SG" --output json)"
  tmp="$(mktemp)"
  {
    if ra_enabled; then
      echo "# Reachability Analyzer: web network interface to data network interface, TCP 5432"
      ra_run "$(tfo web_eni_id)" "$(tfo db_eni_id)" 5432 "$tmp" && cat "$tmp"
      echo
    else
      echo "# Reachability Analyzer is off. Free read of the rules instead."
    fi
    echo "# Rules on the data security group"
    echo "$rules"
  } >"$DIAG" 2>&1
  rm -f "$tmp"
  if echo "$rules" | jq -e --arg d "$DESC" --arg sg "$WEB_SG" \
    '.SecurityGroupRules[] | select(.Description == $d and .ReferencedGroupInfo.GroupId == $sg and .FromPort == 5432)' >/dev/null; then
    echo "VERDICT: the rule named $DESC lets the web security group reach 5432 on the data tier" >>"$DIAG"
    ra_enabled || return 0
    [[ "${RA_FOUND:-unknown}" == true ]]
  else
    echo "VERDICT: the expected rule was not found" >>"$DIAG"
    return 1
  fi
}

drill_restore() {
  local id
  for id in $(rule_ids); do
    aws ec2 revoke-security-group-ingress --region "$REGION" --group-id "$DB_SG" --security-group-rule-ids "$id" >/dev/null || return 1
  done
  wait_row web db 5432 timeout 120
}

drill_main "$@"
