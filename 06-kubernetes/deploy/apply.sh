#!/usr/bin/env bash
# Puts a version of the workload on a cluster. Deploys only: it checks nothing about the result.
# Usage: deploy/apply.sh <context> <v1|v2|bad> [--no-wait]
#
#   v1   creates the namespace, Deployment, PodDisruptionBudget and Service from deploy/k8s/
#   v2   changes the running Deployment to answer "v2" (a rolling update)
#   bad  changes the Deployment to an image tag that does not exist (the rollout stalls)
#
# The cluster is chosen by the KUBECONFIG environment variable and the context argument.
# Optional: ALLOWED_CIDR=<ip>/32 limits who may reach the load balancer (loadBalancerSourceRanges).
# Optional: ROLLOUT_TIMEOUT=<seconds> for the wait after v1 and v2 (default 300).
set -euo pipefail

CTX="${1:-}"
VERSION="${2:-}"
WAIT=1
[[ "${3:-}" == "--no-wait" ]] && WAIT=0
[[ -n "$CTX" && "$VERSION" =~ ^(v1|v2|bad)$ ]] || {
  echo "usage: $0 <context> <v1|v2|bad> [--no-wait]" >&2
  exit 2
}

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib.sh
. "$HERE/lib.sh"
need kubectl jq

NS=lab
DEPLOY="echo"
CONTAINER="echo"
BAD_IMAGE="hashicorp/http-echo:0.0.0-does-not-exist"
kc() { kubectl --context "$CTX" "$@"; }

case "$VERSION" in
  v1)
    kc apply -f "$HERE/k8s/namespace.yaml"
    kc apply -f "$HERE/k8s/deployment.yaml" -f "$HERE/k8s/pdb.yaml"
    if [[ -n "${ALLOWED_CIDR:-}" ]]; then
      patch="$(jq -nc --arg c "$ALLOWED_CIDR" '{spec: {loadBalancerSourceRanges: [$c]}}')"
      kubectl patch --local -f "$HERE/k8s/service.yaml" -p "$patch" -o yaml | kc apply -f -
    else
      kc apply -f "$HERE/k8s/service.yaml"
    fi
    ;;
  v2)
    kc -n "$NS" patch deployment "$DEPLOY" --type=json \
      -p '[{"op":"replace","path":"/spec/template/spec/containers/0/args/0","value":"-text=v2"}]'
    ;;
  bad)
    kc -n "$NS" set image "deployment/$DEPLOY" "$CONTAINER=$BAD_IMAGE"
    WAIT=0 # this rollout is meant to stall
    ;;
esac

if (( WAIT )); then
  kc -n "$NS" rollout status "deployment/$DEPLOY" --timeout="${ROLLOUT_TIMEOUT:-300}s"
fi
log "applied $VERSION"
