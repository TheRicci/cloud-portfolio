#!/usr/bin/env bash
# Drill B on Azure, the routing trap: a route on the app subnet sends the data subnet's range to
# next hop None, which drops the traffic. The NSGs stay correct. NSGs are stateful, so the return-traffic
# mistake from AWS cannot happen here.
CLOUD=azure
DRILL=one-layer-down
# shellcheck source=lib.sh
. "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

RG="$(tfo resource_group)"
RT="$(tfo app_route_table_name)"
ROUTE=drill-no-db

has_route() {
  [[ -n "$(az network route-table route list --resource-group "$RG" --route-table-name "$RT" --query "[?name=='$ROUTE'].name" -o tsv)" ]]
}

drill_break() {
  if ! has_route; then
    az network route-table route create --resource-group "$RG" --route-table-name "$RT" --name "$ROUTE" \
      --address-prefix "$(tfo db_subnet_cidr)" --next-hop-type None >/dev/null || return 1
    touched "route $ROUTE on $RT"
  fi
  wait_row app db 5432 timeout 180 || { log "app to db 5432 never started timing out"; return 1; }
}

drill_diagnose() {
  local out route_json db_cidr
  db_cidr="$(tfo db_subnet_cidr)"
  out="$(az network watcher show-next-hop --resource-group "$RG" --vm "$(tfo app_vm_name)" \
    --source-ip "$APP_IP" --dest-ip "$DB_IP" -o json 2>&1)"
  route_json="$(az network route-table route show --resource-group "$RG" --route-table-name "$RT" --name "$ROUTE" -o json 2>&1 || true)"
  {
    echo "# az network watcher show-next-hop: from the app host to the data host"
    echo "$out"
    echo "# az network route-table route show: $ROUTE on $RT"
    echo "$route_json"
  } >"$DIAG"
  if echo "$out" | jq -e --arg rt "$RT" \
    '.nextHopType == "None" and (.routeTableId | ascii_downcase | contains($rt | ascii_downcase))' >/dev/null 2>&1 &&
    echo "$route_json" | jq -e --arg cidr "$db_cidr" \
      '.nextHopType == "None" and .addressPrefix == $cidr' >/dev/null 2>&1; then
    echo "VERDICT: next hop type None, from the route $ROUTE in the route table $RT" >>"$DIAG"
  else
    echo "VERDICT: next hop was not None from the drill's route" >>"$DIAG"
    return 1
  fi
}

drill_restore() {
  if has_route; then
    az network route-table route delete --resource-group "$RG" --route-table-name "$RT" --name "$ROUTE" >/dev/null || return 1
  fi
  wait_row app db 5432 open 180
}

drill_main "$@"
