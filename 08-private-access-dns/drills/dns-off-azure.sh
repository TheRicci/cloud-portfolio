#!/usr/bin/env bash
# Drill A on Azure: the private DNS zone is unlinked from the virtual network.
# The private endpoint and its record are fine. The network just stops asking that zone.
CLOUD=azure
DRILL=dns-off
# shellcheck source=lib.sh
. "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

RG="$(tfo resource_group)"
ZONE="$(tfo private_zone_name)"
LINK="$(tfo private_zone_link_name)"
VNET="$(tfo vnet_id)"

linked() {
  [[ -n "$(az network private-dns link vnet list --resource-group "$RG" --zone-name "$ZONE" --query "[?name=='$LINK'].name" -o tsv)" ]]
}

drill_break() {
  if linked; then
    az network private-dns link vnet delete --resource-group "$RG" --zone-name "$ZONE" --name "$LINK" --yes >/dev/null || return 1
  fi
  wait_probe_not azure client dns-private-service private 300 || { log "the name kept resolving to a private address"; return 1; }
}

drill_diagnose() {
  {
    echo "# Virtual network links on the private zone (empty means no network is asking this zone)"
    az network private-dns link vnet list --resource-group "$RG" --zone-name "$ZONE" -o json
    echo "# What the private host resolves the storage name to"
    resolve_on client "$(tfo storage_account).blob.core.windows.net"
  } >"$DIAG" 2>&1
  grep -q '^\[\]' "$DIAG"
}

drill_restore() {
  if ! linked; then
    az network private-dns link vnet create --resource-group "$RG" --zone-name "$ZONE" --name "$LINK" \
      --virtual-network "$VNET" --registration-enabled false >/dev/null || return 1
  fi
  wait_probe azure client dns-private-service private 420
}

drill_main "$@"
