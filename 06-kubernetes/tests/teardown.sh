#!/usr/bin/env bash
# Removes everything a session created, in the order that works, then audits for leftovers.
# Safe to run twice. Treats "already gone" as success. Usage: tests/teardown.sh aws|azure
#
# Order matters:
#   1. Delete the workload namespace first. The cloud load balancer is created by Kubernetes, not by
#      Terraform. If it is still there when the network is destroyed, the destroy fails or hangs.
#   2. terraform destroy.
#   3. Remove the local kubeconfig.
#   4. Audit.
set -uo pipefail
CLOUD="${1:-}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$HERE/.." && pwd)"
CTX=none # lib.sh needs it, and nothing here uses a cluster through it
# shellcheck source=lib.sh
. "$HERE/lib.sh"

[[ "$CLOUD" == aws || "$CLOUD" == azure ]] || die "usage: $0 aws|azure"
SESSION_ENV="$ROOT/tests/.session/$CLOUD.env"
[[ -f "$SESSION_ENV" ]] || die "no session file for $CLOUD on this machine; destroy from the console and run audit-leftovers.sh"

# shellcheck source=/dev/null
. "$SESSION_ENV"
if [[ "$CLOUD" == azure ]]; then
  ARM_SUBSCRIPTION_ID="$(az account show --query id -o tsv | tr -d '\r')"
  export ARM_SUBSCRIPTION_ID
fi

KCFG="$ROOT/.kube/$CLOUD.config"
CONTEXT="k8s-lab-$CLOUD"

# ---------------------------------------------------------------- 1. workload first
if [[ -f "$KCFG" ]] && KUBECONFIG="$KCFG" kubectl --context "$CONTEXT" get namespace kube-system >/dev/null 2>&1; then
  log "Deleting the workload namespace (this removes the cloud load balancer)"
  # The Service holds a finalizer until the cloud load balancer is gone, so this waits for it.
  KUBECONFIG="$KCFG" kubectl --context "$CONTEXT" delete namespace "$NAMESPACE" \
    --ignore-not-found --wait=true --timeout=600s || log "namespace delete reported errors"
else
  log "Cluster not reachable (already gone, or never created): skipping the namespace delete"
fi

if [[ "$CLOUD" == aws && -n "${TF_VAR_region:-}" ]]; then
  # Belt and braces: wait until no load balancer remains in the lab network.
  vpc="$(aws ec2 describe-vpcs --region "$TF_VAR_region" --filters "Name=tag:session,Values=${TF_VAR_session_id:-none}" \
    "Name=tag:project,Values=k8s-lab" --query 'Vpcs[0].VpcId' --output text 2>/dev/null | tr -d '\r')"
  if [[ -n "$vpc" && "$vpc" != None ]]; then
    no_lbs() {
      [[ -z "$(aws elb describe-load-balancers --region "$TF_VAR_region" \
        --query "LoadBalancerDescriptions[?VPCId=='$vpc'].LoadBalancerName" --output text | tr -d '\r')" ]] \
        && [[ -z "$(aws elbv2 describe-load-balancers --region "$TF_VAR_region" \
          --query "LoadBalancers[?VpcId=='$vpc'].LoadBalancerArn" --output text | tr -d '\r')" ]]
    }
    wait_until 300 10 no_lbs || log "a load balancer still exists in $vpc; the destroy may fail until it is gone"
  fi
fi

# ---------------------------------------------------------------- 2. terraform destroy
terraform -chdir="$ROOT/$CLOUD" destroy -auto-approve -input=false || log "terraform destroy reported errors"

# ---------------------------------------------------------------- 3. local credentials
rm -f "$KCFG"

# ---------------------------------------------------------------- 4. audit
if [[ "$CLOUD" == aws ]]; then
  # shellcheck disable=SC2154  # TF_VAR_* come from the sourced session file
  REGION="${TF_VAR_region:?}" SESSION_ID="${TF_VAR_session_id:-}" "$HERE/audit-leftovers.sh" aws
else
  "$HERE/audit-leftovers.sh" azure
fi
