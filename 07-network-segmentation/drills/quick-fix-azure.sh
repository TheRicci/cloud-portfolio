#!/usr/bin/env bash
# Drill A on Azure, the quick fix: the data NSG allows 5432 from the web subnet at priority 90,
# so it beats the deny at 4000.
CLOUD=azure
DRILL=quick-fix
# shellcheck source=lib.sh
. "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

RG="$(tfo resource_group)"
NSG="$(tfo db_nsg_name)"
RULE=AllowWebToDb-drill

has_rule() {
  [[ -n "$(az network nsg rule list --resource-group "$RG" --nsg-name "$NSG" --query "[?name=='$RULE'].name" -o tsv)" ]]
}

drill_break() {
  if ! has_rule; then
    az network nsg rule create --resource-group "$RG" --nsg-name "$NSG" --name "$RULE" --priority 90 \
      --direction Inbound --access Allow --protocol Tcp --source-address-prefixes "$(tfo web_subnet_cidr)" \
      --source-port-ranges '*' --destination-address-prefixes '*' --destination-port-ranges 5432 >/dev/null || return 1
    touched "nsg-rule $RULE on $NSG"
  fi
  wait_row web db 5432 open 180 || { log "web to db 5432 never opened"; return 1; }
}

drill_diagnose() {
  local out
  # IP flow verify: would the data host accept this flow? Network Watcher is on by default per region (verify).
  out="$(az network watcher test-ip-flow --resource-group "$RG" --vm "$(tfo db_vm_name)" --direction Inbound --protocol TCP \
    --local "$DB_IP:5432" --remote "$WEB_PRIVATE:50000" -o json 2>&1)"
  {
    echo "# az network watcher test-ip-flow: inbound TCP to the data host on 5432, from the web host"
    echo "$out"
  } >"$DIAG"
  if echo "$out" | jq -e --arg r "$RULE" '.access == "Allow" and (.ruleName | contains($r))' >/dev/null 2>&1; then
    echo "VERDICT: Allow, by the rule $RULE that the drill added" >>"$DIAG"
  else
    echo "VERDICT: the expected rule was not named" >>"$DIAG"
    return 1
  fi
}

drill_restore() {
  if has_rule; then
    az network nsg rule delete --resource-group "$RG" --nsg-name "$NSG" --name "$RULE" >/dev/null || return 1
  fi
  wait_row web db 5432 timeout 180
}

drill_main "$@"
