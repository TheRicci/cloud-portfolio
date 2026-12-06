#!/usr/bin/env bash
# Drill C on Azure: an NSG rule on the private subnet blocks HTTPS to the endpoint subnet.
# DNS still returns the right private address, but the packets are dropped on the way.
CLOUD=azure
DRILL=firewall
# shellcheck source=lib.sh
. "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

RG="$(tfo resource_group)"
NSG="$(tfo private_nsg_name)"
EP_CIDR="$(tfo endpoint_subnet_cidr)"
RULE=DenyEndpoint443

has_rule() {
  [[ -n "$(az network nsg rule list --resource-group "$RG" --nsg-name "$NSG" --query "[?name=='$RULE'].name" -o tsv)" ]]
}

drill_break() {
  if ! has_rule; then
    az network nsg rule create --resource-group "$RG" --nsg-name "$NSG" --name "$RULE" --priority 100 \
      --direction Outbound --access Deny --protocol Tcp --destination-port-ranges 443 \
      --destination-address-prefixes "$EP_CIDR" >/dev/null || return 1
  fi
  wait_probe azure client service-call timeout 240 || { log "blob calls never started timing out"; return 1; }
}

drill_diagnose() {
  {
    echo "# Rules on the private subnet's NSG"
    az network nsg rule list --resource-group "$RG" --nsg-name "$NSG" -o json
    echo "# What the private host resolves the storage name to (still the private address)"
    resolve_on client "$(tfo storage_account).blob.core.windows.net"
  } >"$DIAG" 2>&1
  grep -q "\"name\": \"$RULE\"" "$DIAG"
}

drill_restore() {
  if has_rule; then
    az network nsg rule delete --resource-group "$RG" --nsg-name "$NSG" --name "$RULE" >/dev/null || return 1
  fi
  wait_probe azure client service-call ok 300
}

drill_main "$@"
