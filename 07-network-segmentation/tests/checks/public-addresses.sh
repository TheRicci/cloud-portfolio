#!/usr/bin/env bash
# Passes only if the lab has exactly one public address, and it is attached to the web host.
# It exists for drill C. Read-only. Usage: tests/checks/public-addresses.sh <aws|azure>
set -uo pipefail

CLOUD="${1:-}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../lib.sh
. "$HERE/../lib.sh"
load_hosts "${CLOUD:?usage: $0 aws|azure}"

case "$CLOUD" in
  aws)
    need aws
    # Addresses attached to any network interface in the VPC, plus any Elastic IP that is allocated but unattached.
    found="$({
      aws ec2 describe-network-interfaces --region "$REGION" --filters "Name=vpc-id,Values=$VPC_ID" \
        --query 'NetworkInterfaces[].Association.PublicIp' --output text
      aws ec2 describe-addresses --region "$REGION" --filters "Name=tag:project,Values=net-lab" \
        --query 'Addresses[].PublicIp' --output text
    } | tr '\t' '\n' | grep -E '^[0-9.]+$' | sort -u)"
    ;;
  azure)
    need az
    found="$(az network public-ip list --resource-group "$RESOURCE_GROUP" --query '[].ipAddress' -o tsv | grep -E '^[0-9.]+$' | sort -u)"
    ;;
  *)
    die "usage: $0 aws|azure"
    ;;
esac

count="$(printf '%s\n' "$found" | grep -c . || true)"
if [[ "$count" == 1 && "$found" == "$WEB_PUBLIC" ]]; then
  echo "ok: one public address, on the web host ($WEB_PUBLIC)" >&2
  exit 0
fi
echo "fail: expected only $WEB_PUBLIC, found: $(printf '%s' "$found" | tr '\n' ' ')" >&2
exit 1
