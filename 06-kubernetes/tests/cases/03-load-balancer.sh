#!/usr/bin/env bash
# Case 3: the plain Service of type LoadBalancer gets an external address.
# Also records what kind of load balancer each cloud built, which is the headline difference.
# shellcheck source=../lib.sh
. "$(dirname "${BASH_SOURCE[0]}")/../lib.sh"

lb_type_aws() {
  local host=$1 region found type
  region="$(grep -oE '[a-z]{2}-[a-z]+-[0-9]+' <<<"$host" | head -n 1)"
  if [[ -z "$region" ]] || ! command -v aws >/dev/null 2>&1; then
    echo unknown
    return
  fi
  found="$(aws elb describe-load-balancers --region "$region" \
    --query "LoadBalancerDescriptions[?DNSName=='$host'].LoadBalancerName" --output text 2>/dev/null | tr -d '\r')"
  if [[ -n "$found" ]]; then
    echo "classic"
    return
  fi
  type="$(aws elbv2 describe-load-balancers --region "$region" \
    --query "LoadBalancers[?DNSName=='$host'].Type" --output text 2>/dev/null | tr -d '\r')"
  echo "${type:-unknown}"
}

lb_type_azure() {
  local ip=$1 rg sku
  command -v az >/dev/null 2>&1 || {
    echo unknown
    return
  }
  rg="$(az network public-ip list --query "[?ipAddress=='$ip'].resourceGroup | [0]" -o tsv 2>/dev/null | tr -d '\r')"
  if [[ -n "$rg" ]]; then
    sku="$(az network lb list -g "$rg" --query "[?name=='kubernetes'].sku.name | [0]" -o tsv 2>/dev/null | tr -d '\r')"
  else
    sku="$(az network lb list --query "[?name=='kubernetes'].sku.name | [0]" -o tsv 2>/dev/null | tr -d '\r')"
  fi
  echo "${sku:-unknown}"
}

t="$(now)"
wait_until "$TIMEOUT_LB_ADDRESS" 5 has_address || fail "no external address within ${TIMEOUT_LB_ADDRESS}s"
obs address_seconds "$(($(now) - t))"
addr="$(lb_address)"
if [[ "$addr" =~ ^[0-9.]+$ ]]; then
  obs address_kind "ip"
else
  obs address_kind "dns-name"
fi
obs address "$addr"
pass "Service has an external address"

case "$(cloud_name)" in
  aws) obs load_balancer_type "$(lb_type_aws "$addr")" ;;
  azure) obs load_balancer_type "$(lb_type_azure "$addr")" ;;
  *) obs load_balancer_type unknown ;;
esac
obs service_ports "$(k get service "$SERVICE" -o jsonpath='{.spec.ports[0].port}->{.spec.ports[0].targetPort}')"
obs service_node_port "$(k get service "$SERVICE" -o jsonpath='{.spec.ports[0].nodePort}')"
