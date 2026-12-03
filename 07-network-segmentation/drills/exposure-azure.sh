#!/usr/bin/env bash
# Drill C on Azure, accidental exposure: a public IP on the data host's network interface, and 5432
# allowed from your /32 at priority 90. No route is needed, because the default route to the internet
# already exists. The explicit DenyInternetOutbound on the data NSG still applies, so row 17 stays timeout.
CLOUD=azure
DRILL=exposure
# shellcheck source=lib.sh
. "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

RG="$(tfo resource_group)"
NSG="$(tfo db_nsg_name)"
NIC="$(tfo db_nic_name)"
IPCONFIG=internal
PIP=pip-net-lab-drill-exposure
RULE=AllowMyIpToDb-drill

has_rule() {
  [[ -n "$(az network nsg rule list --resource-group "$RG" --nsg-name "$NSG" --query "[?name=='$RULE'].name" -o tsv)" ]]
}

has_pip() {
  [[ -n "$(az network public-ip list --resource-group "$RG" --query "[?name=='$PIP'].name" -o tsv)" ]]
}

attached_pip() {
  az network nic ip-config show --resource-group "$RG" --nic-name "$NIC" --name "$IPCONFIG" --query 'publicIPAddress.id' -o tsv 2>/dev/null
}

pip_address() {
  az network public-ip show --resource-group "$RG" --name "$PIP" --query ipAddress -o tsv 2>/dev/null
}

drill_break() {
  local ip
  if ! has_pip; then
    az network public-ip create --resource-group "$RG" --name "$PIP" --sku Standard --allocation-method Static \
      --tags project=net-lab drill=exposure >/dev/null || return 1
    touched "public-ip $PIP"
  fi
  if [[ -z "$(attached_pip)" ]]; then
    az network nic ip-config update --resource-group "$RG" --nic-name "$NIC" --name "$IPCONFIG" --public-ip-address "$PIP" >/dev/null || return 1
  fi
  if ! has_rule; then
    az network nsg rule create --resource-group "$RG" --nsg-name "$NSG" --name "$RULE" --priority 90 \
      --direction Inbound --access Allow --protocol Tcp --source-address-prefixes "$MY_IP/32" \
      --source-port-ranges '*' --destination-address-prefixes '*' --destination-port-ranges 5432 >/dev/null || return 1
    touched "nsg-rule $RULE on $NSG"
  fi
  ip="$(pip_address)"
  wait_outside "$ip" 5432 open 180 || { log "the data host's public address never answered on 5432"; return 1; }
}

drill_diagnose() {
  local ip out outcome
  ip="$(pip_address)"
  outcome="$(outside "${ip:-0.0.0.0}" 5432)"
  out="$(az network watcher test-ip-flow --resource-group "$RG" --vm "$(tfo db_vm_name)" --direction Inbound --protocol TCP \
    --local "$DB_IP:5432" --remote "$MY_IP:50000" -o json 2>&1)"
  {
    echo "# az network watcher test-ip-flow: inbound TCP to the data host on 5432, from your own address. Allow plus the rule name means exposed."
    echo "$out"
    echo "# Outside probe from your machine to ${ip:-none}:5432 returned: $outcome"
  } >"$DIAG"
  if [[ "$outcome" == open ]] && echo "$out" | jq -e --arg r "$RULE" '.access == "Allow" and (.ruleName | contains($r))' >/dev/null 2>&1; then
    echo "VERDICT: Allow by the rule $RULE, and the outside probe is open: the data host is exposed" >>"$DIAG"
  else
    echo "VERDICT: the expected cause was not found" >>"$DIAG"
    return 1
  fi
}

drill_restore() {
  if has_rule; then
    az network nsg rule delete --resource-group "$RG" --nsg-name "$NSG" --name "$RULE" >/dev/null || return 1
  fi
  if [[ -n "$(attached_pip)" ]]; then
    # Verify: removing the address from an IP configuration with --remove.
    az network nic ip-config update --resource-group "$RG" --nic-name "$NIC" --name "$IPCONFIG" --remove publicIpAddress >/dev/null || return 1
  fi
  if has_pip; then
    az network public-ip delete --resource-group "$RG" --name "$PIP" || return 1
  fi
  return 0
}

drill_main "$@"
