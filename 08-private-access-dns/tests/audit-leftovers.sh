#!/usr/bin/env bash
# Lists anything this project may have left in the cloud. Exits 1 if anything remains.
# Usage: audit-leftovers.sh aws|azure   (REGION must be set for aws)
set -uo pipefail
CLOUD="${1:-}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib.sh
. "$HERE/lib.sh"

leftovers=0
report() {
  if [[ -n "${2//[[:space:]]/}" ]]; then
    log "LEFTOVER $1: $2"
    leftovers=1
  fi
}

case "$CLOUD" in
  aws)
    : "${REGION:?set REGION}"
    tagf="Name=tag:project,Values=pa-lab"
    report instances "$(aws ec2 describe-instances --region "$REGION" --filters "$tagf" \
      Name=instance-state-name,Values=pending,running,stopping,stopped \
      --query 'Reservations[].Instances[].InstanceId' --output text)"
    report volumes "$(aws ec2 describe-volumes --region "$REGION" --filters "$tagf" \
      --query 'Volumes[].VolumeId' --output text)"
    report addresses "$(aws ec2 describe-addresses --region "$REGION" --filters "$tagf" \
      --query 'Addresses[].PublicIp' --output text)"
    report vpc-endpoints "$(aws ec2 describe-vpc-endpoints --region "$REGION" --filters "$tagf" \
      --query "VpcEndpoints[?State!='deleted'].VpcEndpointId" --output text)"
    report key-pairs "$(aws ec2 describe-key-pairs --region "$REGION" --filters "$tagf" \
      --query 'KeyPairs[].KeyName' --output text)"
    report security-groups "$(aws ec2 describe-security-groups --region "$REGION" --filters "$tagf" \
      --query 'SecurityGroups[].GroupId' --output text)"
    report route-tables "$(aws ec2 describe-route-tables --region "$REGION" --filters "$tagf" \
      --query 'RouteTables[].RouteTableId' --output text)"
    report subnets "$(aws ec2 describe-subnets --region "$REGION" --filters "$tagf" \
      --query 'Subnets[].SubnetId' --output text)"
    report internet-gateways "$(aws ec2 describe-internet-gateways --region "$REGION" --filters "$tagf" \
      --query 'InternetGateways[].InternetGatewayId' --output text)"
    vpcs="$(aws ec2 describe-vpcs --region "$REGION" --filters "$tagf" --query 'Vpcs[].VpcId' --output text)"
    report vpcs "$vpcs"
    for v in $vpcs; do
      report "network-interfaces-in-$v" "$(aws ec2 describe-network-interfaces --region "$REGION" \
        --filters "Name=vpc-id,Values=$v" --query 'NetworkInterfaces[].NetworkInterfaceId' --output text)"
    done
    report s3-buckets "$(aws s3api list-buckets --query "Buckets[?starts_with(Name, 'pa-lab-')].Name" --output text)"
    report iam-roles "$(aws iam list-roles --query "Roles[?starts_with(RoleName, 'pa-lab-')].RoleName" --output text)"
    report instance-profiles "$(aws iam list-instance-profiles \
      --query "InstanceProfiles[?starts_with(InstanceProfileName, 'pa-lab-')].InstanceProfileName" --output text)"
    ;;
  azure)
    report resource-groups "$(az group list --query "[?starts_with(name, 'rg-pa-lab')].name" -o tsv)"
    report tagged-resources "$(az resource list --tag project=pa-lab --query '[].id' -o tsv)"
    ;;
  *)
    die "usage: $0 aws|azure"
    ;;
esac

if (( leftovers )); then
  log "AUDIT FAILED: the resources above keep costing money until deleted."
  exit 1
fi
log "Audit clean: nothing tagged project=pa-lab remains."
