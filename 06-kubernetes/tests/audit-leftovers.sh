#!/usr/bin/env bash
# Lists anything this project may have left in the cloud. Exits 1 if anything remains.
# Usage: audit-leftovers.sh aws|azure
#   aws:   REGION must be set. SESSION_ID is optional but lets it find load balancers and disks
#          that Kubernetes created, which carry the cluster tag and not the project tag.
#   azure: no variables needed.
set -uo pipefail
CLOUD="${1:-}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CTX=none # lib.sh needs it, and nothing here uses a cluster through it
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
    tagf="Name=tag:project,Values=k8s-lab"
    cluster_tag="kubernetes.io/cluster/k8s-lab-${SESSION_ID:-*}"

    report eks-clusters "$(aws eks list-clusters --region "$REGION" \
      --query "clusters[?starts_with(@, 'k8s-lab-')]" --output text)"
    report instances "$(aws ec2 describe-instances --region "$REGION" --filters "$tagf" \
      Name=instance-state-name,Values=pending,running,stopping,stopped \
      --query 'Reservations[].Instances[].InstanceId' --output text)"
    report volumes "$(aws ec2 describe-volumes --region "$REGION" --filters "$tagf" \
      --query 'Volumes[].VolumeId' --output text)"
    report volumes-from-kubernetes "$(aws ec2 describe-volumes --region "$REGION" \
      --filters "Name=tag-key,Values=$cluster_tag" --query 'Volumes[].VolumeId' --output text)"
    report addresses "$(aws ec2 describe-addresses --region "$REGION" --filters "$tagf" \
      --query 'Addresses[].PublicIp' --output text)"
    report nat-gateways "$(aws ec2 describe-nat-gateways --region "$REGION" \
      --filter "$tagf" Name=state,Values=pending,available \
      --query 'NatGateways[].NatGatewayId' --output text)"
    report security-groups "$(aws ec2 describe-security-groups --region "$REGION" --filters "$tagf" \
      --query 'SecurityGroups[].GroupId' --output text)"
    report security-groups-from-kubernetes "$(aws ec2 describe-security-groups --region "$REGION" \
      --filters "Name=tag-key,Values=$cluster_tag" --query 'SecurityGroups[].GroupId' --output text)"
    report internet-gateways "$(aws ec2 describe-internet-gateways --region "$REGION" --filters "$tagf" \
      --query 'InternetGateways[].InternetGatewayId' --output text)"
    vpcs="$(aws ec2 describe-vpcs --region "$REGION" --filters "$tagf" --query 'Vpcs[].VpcId' --output text)"
    report vpcs "$vpcs"
    for v in $vpcs; do
      report "network-interfaces-in-$v" "$(aws ec2 describe-network-interfaces --region "$REGION" \
        --filters "Name=vpc-id,Values=$v" --query 'NetworkInterfaces[].NetworkInterfaceId' --output text)"
    done
    # Load balancers made by Kubernetes carry the cluster tag; the tagging API covers classic and v2.
    report load-balancers "$(aws resourcegroupstaggingapi get-resources --region "$REGION" \
      --resource-type-filters elasticloadbalancing \
      --tag-filters "Key=${cluster_tag}" --query 'ResourceTagMappingList[].ResourceARN' --output text 2>/dev/null)"
    report tagged-resources "$(aws resourcegroupstaggingapi get-resources --region "$REGION" \
      --tag-filters Key=project,Values=k8s-lab --query 'ResourceTagMappingList[].ResourceARN' --output text)"
    report iam-roles "$(aws iam list-roles \
      --query "Roles[?starts_with(RoleName, 'k8s-lab-')].RoleName" --output text)"
    [[ -n "${SESSION_ID:-}" ]] || log "note: SESSION_ID not set, so the check for load balancers made by Kubernetes cannot match them; the other checks still ran"
    ;;
  azure)
    report resource-groups "$(az group list \
      --query "[?starts_with(name, 'rg-k8s-lab') || starts_with(name, 'MC_rg-k8s-lab')].name" -o tsv)"
    report tagged-resources "$(az resource list --tag project=k8s-lab --query '[].id' -o tsv)"
    ;;
  *)
    die "usage: $0 aws|azure"
    ;;
esac

if (( leftovers )); then
  log "AUDIT FAILED: the resources above keep costing money until deleted."
  exit 1
fi
log "Audit clean: nothing from the k8s-lab project remains."
