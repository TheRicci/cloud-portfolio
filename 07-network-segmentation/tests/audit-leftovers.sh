#!/usr/bin/env bash
# Prints each leftover with the command that removes it, and nothing else when the account is clean.
# Exits 1 if anything remains. Usage: audit-leftovers.sh aws|azure   (REGION must be set for aws)
set -uo pipefail
CLOUD="${1:-}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib.sh
. "$HERE/lib.sh"

leftovers=0
# report <kind> <ids> <removal command with ID in place of the id>
report() {
  local id
  for id in $2; do
    log "LEFTOVER $1: $id    remove with: ${3//ID/$id}"
    leftovers=1
  done
}

case "$CLOUD" in
  aws)
    need aws
    : "${REGION:?set REGION}"
    A=(aws ec2)
    tagf="Name=tag:project,Values=net-lab"
    report instance "$("${A[@]}" describe-instances --region "$REGION" --filters "$tagf" \
      Name=instance-state-name,Values=pending,running,stopping,stopped \
      --query 'Reservations[].Instances[].InstanceId' --output text)" "aws ec2 terminate-instances --region $REGION --instance-ids ID"
    report volume "$("${A[@]}" describe-volumes --region "$REGION" --filters "$tagf" \
      --query 'Volumes[].VolumeId' --output text)" "aws ec2 delete-volume --region $REGION --volume-id ID"
    # A forgotten Elastic IP costs $0.005 an hour.
    report elastic-ip "$("${A[@]}" describe-addresses --region "$REGION" --filters "$tagf" \
      --query 'Addresses[].AllocationId' --output text)" "aws ec2 release-address --region $REGION --allocation-id ID"
    report key-pair "$("${A[@]}" describe-key-pairs --region "$REGION" --filters "$tagf" \
      --query 'KeyPairs[].KeyName' --output text)" "aws ec2 delete-key-pair --region $REGION --key-name ID"
    report security-group "$("${A[@]}" describe-security-groups --region "$REGION" --filters "$tagf" \
      --query 'SecurityGroups[].GroupId' --output text)" "aws ec2 delete-security-group --region $REGION --group-id ID"
    report network-acl "$("${A[@]}" describe-network-acls --region "$REGION" --filters "$tagf" \
      --query 'NetworkAcls[].NetworkAclId' --output text)" "aws ec2 delete-network-acl --region $REGION --network-acl-id ID"
    report route-table "$("${A[@]}" describe-route-tables --region "$REGION" --filters "$tagf" \
      --query 'RouteTables[].RouteTableId' --output text)" "aws ec2 delete-route-table --region $REGION --route-table-id ID"
    report subnet "$("${A[@]}" describe-subnets --region "$REGION" --filters "$tagf" \
      --query 'Subnets[].SubnetId' --output text)" "aws ec2 delete-subnet --region $REGION --subnet-id ID"
    report internet-gateway "$("${A[@]}" describe-internet-gateways --region "$REGION" --filters "$tagf" \
      --query 'InternetGateways[].InternetGatewayId' --output text)" "detach it from its VPC, then: aws ec2 delete-internet-gateway --region $REGION --internet-gateway-id ID"
    vpcs="$("${A[@]}" describe-vpcs --region "$REGION" --filters "$tagf" --query 'Vpcs[].VpcId' --output text)"
    report vpc "$vpcs" "aws ec2 delete-vpc --region $REGION --vpc-id ID"
    for v in $vpcs; do
      report "network-interface-in-$v" "$("${A[@]}" describe-network-interfaces --region "$REGION" \
        --filters "Name=vpc-id,Values=$v" --query 'NetworkInterfaces[].NetworkInterfaceId' --output text)" \
        "aws ec2 delete-network-interface --region $REGION --network-interface-id ID"
    done
    # Reachability Analyzer objects have no tag filter I could confirm, so the tag is matched client-side (verify).
    report insights-analysis "$("${A[@]}" describe-network-insights-analyses --region "$REGION" \
      --query "NetworkInsightsAnalyses[?Tags[?Key=='project' && Value=='net-lab']].NetworkInsightsAnalysisId" --output text)" \
      "aws ec2 delete-network-insights-analysis --region $REGION --network-insights-analysis-id ID"
    report insights-path "$("${A[@]}" describe-network-insights-paths --region "$REGION" \
      --query "NetworkInsightsPaths[?Tags[?Key=='project' && Value=='net-lab']].NetworkInsightsPathId" --output text)" \
      "aws ec2 delete-network-insights-path --region $REGION --network-insights-path-id ID"
    ;;
  azure)
    need az
    report resource-group "$(az group list --query "[?starts_with(name, 'rg-net-lab')].name" -o tsv)" "az group delete --name ID --yes"
    # NetworkWatcherRG is created by Azure for the region, is free and is expected. It is not listed here on purpose.
    report tagged-resource "$(az resource list --tag project=net-lab --query '[].id' -o tsv)" "az resource delete --ids ID"
    ;;
  *)
    die "usage: $0 aws|azure"
    ;;
esac

if (( leftovers )); then
  log "AUDIT FAILED: the resources above keep costing money until deleted."
  exit 1
fi
log "Audit clean: nothing tagged project=net-lab remains."
[[ "$CLOUD" == azure ]] && log "NetworkWatcherRG may still exist. That is expected and free. Do not delete it."
exit 0
