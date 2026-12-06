#!/usr/bin/env bash
# Drill B on Azure: the record that points the storage name at the private endpoint is deleted.
# The zone is linked and the endpoint exists, but the zone has nothing to answer with.
CLOUD=azure
DRILL=path-gone
# shellcheck source=lib.sh
. "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

RG="$(tfo resource_group)"
ZONE="$(tfo private_zone_name)"
ACCT="$(tfo storage_account)"
PE_IP="$(tfo private_endpoint_ip)"

has_record() {
  [[ -n "$(az network private-dns record-set a list --resource-group "$RG" --zone-name "$ZONE" --query "[?name=='$ACCT'].name" -o tsv)" ]]
}

drill_break() {
  if has_record; then
    az network private-dns record-set a delete --resource-group "$RG" --zone-name "$ZONE" --name "$ACCT" --yes >/dev/null || return 1
  fi
  wait_probe_not azure client dns-private-service private 300 || { log "the name kept resolving to a private address"; return 1; }
}

drill_diagnose() {
  {
    echo "# A records in the private zone (the storage account's record should be listed here, and is not)"
    az network private-dns record-set a list --resource-group "$RG" --zone-name "$ZONE" -o json
    echo "# What the private host resolves the storage name to"
    resolve_on client "$ACCT.blob.core.windows.net"
  } >"$DIAG" 2>&1
  grep -q '^\[\]' "$DIAG"
}

drill_restore() {
  if ! has_record; then
    az network private-dns record-set a create --resource-group "$RG" --zone-name "$ZONE" --name "$ACCT" --ttl 10 >/dev/null || return 1
    az network private-dns record-set a add-record --resource-group "$RG" --zone-name "$ZONE" \
      --record-set-name "$ACCT" --ipv4-address "$PE_IP" >/dev/null || return 1
  fi
  wait_probe azure client dns-private-service private 420
}

drill_main "$@"
