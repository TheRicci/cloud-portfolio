#!/usr/bin/env bash
# One full session on one cloud: create the cluster, deploy, test, collect evidence, tear down.
# Usage: deploy/session.sh aws|azure
#
# Environment:
#   REGION          required. Cloud region (AWS region, or Azure location).
#   K8S_VERSION     required. Kubernetes minor version, for example 1.34. Use the same on both clouds.
#   AWS_NODE_TYPE   optional. Default t3.medium.
#   AZURE_NODE_SIZE optional. Default Standard_D2s_v5 (verify price and system pool rules first).
#   TF_INIT_ARGS    optional. Extra arguments for terraform init (for example -backend-config=...).
#   MAX_SESSION_SECONDS optional. Hard limit before testing is skipped and teardown starts. Default 5400.
#
# This script only calls the other scripts and records timings. It holds no test logic.
# The teardown runs on every exit, including errors and Ctrl-C.
set -euo pipefail

CLOUD="${1:-}"
if [[ "$CLOUD" != aws && "$CLOUD" != azure ]]; then
  echo "usage: $0 aws|azure" >&2
  exit 2
fi

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$HERE/.." && pwd)"
RESULTS_DIR="$ROOT/tests/results/$CLOUD"
SESSION_DIR="$ROOT/tests/.session"
mkdir -p "$RESULTS_DIR" "$SESSION_DIR"
LOG_FILE="$RESULTS_DIR/session-log.md"
RESULTS_FILE="$RESULTS_DIR/session.json"
SESSION_ENV="$SESSION_DIR/$CLOUD.env"
# shellcheck source=lib.sh
. "$HERE/lib.sh"

: >"$LOG_FILE"
echo '{}' >"$RESULTS_FILE"

APPLIED=0
TEST_FAILURES=0
SESSION_START="$(now)"
MAX_SESSION_SECONDS="${MAX_SESSION_SECONDS:-5400}"

# shellcheck disable=SC2329  # runs through the EXIT trap
on_exit() {
  local rc=$?
  trap - EXIT INT TERM
  if (( APPLIED )); then
    log "Tearing down"
    if ! "$ROOT/tests/teardown.sh" "$CLOUD" 2>&1 | tee -a "$LOG_FILE"; then
      log "TEARDOWN OR AUDIT FAILED: resources may remain and keep costing money"
      rc=1
    fi
    res_set .total_seconds "$(($(now) - SESSION_START))" || true
  fi
  exit "$rc"
}

over_time() {
  (( $(now) - SESSION_START > MAX_SESSION_SECONDS ))
}

# ---------------------------------------------------------------- 1. preflight
: "${REGION:?set REGION to the cloud region you will use}"
: "${K8S_VERSION:?set K8S_VERSION, for example 1.34, and use the same minor on both clouds}"

need terraform kubectl jq curl
case "$CLOUD" in
  aws)
    need aws
    aws sts get-caller-identity >/dev/null 2>&1 || die "AWS credentials are not working"
    NODE_DESC="${AWS_NODE_TYPE:-t3.medium} x 2"
    COST_NOTE="about \$0.25 to \$0.30 per hour (EKS control plane \$0.10, two t3.medium nodes, one load balancer, public IPv4 addresses). Unverified."
    ;;
  azure)
    need az
    az account show >/dev/null 2>&1 || die "run az login first"
    ARM_SUBSCRIPTION_ID="$(az account show --query id -o tsv | tr -d '\r')"
    export ARM_SUBSCRIPTION_ID
    for ns in Microsoft.ContainerService Microsoft.Network Microsoft.Compute; do
      [[ "$(az provider show --namespace "$ns" --query registrationState -o tsv 2>/dev/null | tr -d '\r')" == Registered ]] \
        || die "resource provider $ns is not registered. Run: az provider register --namespace $ns"
    done
    NODE_DESC="${AZURE_NODE_SIZE:-Standard_D2s_v5} x 2"
    COST_NOTE="about \$0.25 to \$0.45 per hour (Free tier control plane, two nodes, one load balancer, public IPs). Unverified."
    ;;
esac

# ---------------------------------------------------------------- 2. guardrails
log "Cloud: $CLOUD   Region: $REGION   Kubernetes: $K8S_VERSION   Nodes: $NODE_DESC"
log "Estimated cost: $COST_NOTE"
log "Hard time limit: $((MAX_SESSION_SECONDS / 60)) minutes. A forgotten cluster costs roughly \$150 to \$200 a month."
confirm "Have you created a budget alert on this cloud?" yes

MY_IP="$(curl -fsS https://checkip.amazonaws.com | tr -d '[:space:]')"
[[ "$MY_IP" =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ ]] || die "could not detect your public IPv4 address"
SESSION_ID="s$(date +%m%d%H%M)"

export TF_VAR_session_id="$SESSION_ID"
export TF_VAR_kubernetes_version="$K8S_VERSION"
export TF_VAR_api_allowed_cidr="$MY_IP/32"
export ALLOWED_CIDR="$MY_IP/32"
if [[ "$CLOUD" == aws ]]; then
  export TF_VAR_region="$REGION"
  [[ -z "${AWS_NODE_TYPE:-}" ]] || export TF_VAR_node_instance_type="$AWS_NODE_TYPE"
  SAVED_VARS=(TF_VAR_region TF_VAR_session_id TF_VAR_kubernetes_version TF_VAR_api_allowed_cidr)
else
  export TF_VAR_location="$REGION"
  [[ -z "${AZURE_NODE_SIZE:-}" ]] || export TF_VAR_node_vm_size="$AZURE_NODE_SIZE"
  SAVED_VARS=(TF_VAR_location TF_VAR_session_id TF_VAR_kubernetes_version TF_VAR_api_allowed_cidr)
fi
[[ -z "${TF_VAR_node_instance_type:-}" ]] || SAVED_VARS+=(TF_VAR_node_instance_type)
[[ -z "${TF_VAR_node_vm_size:-}" ]] || SAVED_VARS+=(TF_VAR_node_vm_size)

# Saved so teardown.sh can run later from the same machine. Git-ignored. Not secret, but personal.
{
  for v in "${SAVED_VARS[@]}"; do
    printf 'export %s=%q\n' "$v" "${!v}"
  done
} >"$SESSION_ENV"

res_set .meta "$(jq -n --arg cloud "$CLOUD" --arg sid "$SESSION_ID" --arg region "$REGION" \
  --arg version "$K8S_VERSION" --arg nodes "$NODE_DESC" --arg date "$(date -u +%FT%TZ)" \
  '{cloud: $cloud, session_id: $sid, region: $region, kubernetes_version_requested: $version, nodes: $nodes, started_utc: $date}')"

# ---------------------------------------------------------------- 3. plan, go-ahead, create
TF_DIR="$ROOT/$CLOUD"
read -r -a INIT_ARGS <<<"${TF_INIT_ARGS:-}"
terraform -chdir="$TF_DIR" init -input=false ${INIT_ARGS[@]+"${INIT_ARGS[@]}"}
terraform -chdir="$TF_DIR" plan -input=false -out=tfplan
confirm "Review the plan above. This creates billable resources." "apply $CLOUD"

trap on_exit EXIT
trap 'exit 130' INT TERM
APPLIED=1 # set before apply so a half-finished apply is still cleaned up

T="$(now)"
terraform -chdir="$TF_DIR" apply -input=false tfplan
CREATE_SECONDS=$(($(now) - T))
log "cluster created in ${CREATE_SECONDS}s"
res_set .timing_create_cluster_seconds "$CREATE_SECONDS"

T="$(now)"
KUBECONFIG="$("$HERE/get-kubeconfig.sh" "$CLOUD")"
export KUBECONFIG
CTX="k8s-lab-$CLOUD"
wait_until 300 10 kubectl --context "$CTX" get nodes || die "the cluster API is not reachable from this machine"
res_set .timing_kubeconfig_and_api_seconds "$(($(now) - T))"

# ---------------------------------------------------------------- 4. deploy
if over_time; then
  log "Hard time limit passed: skipping deploy and tests"
  TEST_FAILURES=1
else
  T="$(now)"
  if "$HERE/apply.sh" "$CTX" v1 2>&1 | tee -a "$LOG_FILE"; then
    res_set .timing_deploy_v1_seconds "$(($(now) - T))"
  else
    log "FAIL: deploy of v1 did not complete"
    TEST_FAILURES=1
  fi
fi

# ---------------------------------------------------------------- 5. test
if (( TEST_FAILURES == 0 )) && ! over_time; then
  set +e
  "$ROOT/tests/run-tests.sh" "$CTX" "$RESULTS_DIR" 2>&1 | tee -a "$LOG_FILE"
  TEST_FAILURES="${PIPESTATUS[0]}"
  set -e
  [[ "$TEST_FAILURES" =~ ^[0-9]+$ ]] || TEST_FAILURES=1
  log "test cases failed: $TEST_FAILURES"
else
  log "Tests skipped"
  TEST_FAILURES=$((TEST_FAILURES > 0 ? TEST_FAILURES : 1))
fi
res_set .test_cases_failed "$TEST_FAILURES"

# ---------------------------------------------------------------- 6. evidence, before anything is destroyed
{
  kubectl --context "$CTX" get nodes -o wide >"$RESULTS_DIR/nodes.txt"
  kubectl --context "$CTX" get pods -A -o wide >"$RESULTS_DIR/pods.txt"
  kubectl --context "$CTX" -n lab describe service echo | sed "s/$MY_IP/<ALLOWED_IP>/g" >"$RESULTS_DIR/service.txt"
  kubectl --context "$CTX" -n lab describe deployment echo >"$RESULTS_DIR/deployment.txt"
  kubectl --context "$CTX" -n lab rollout history deployment/echo >"$RESULTS_DIR/rollout-history.txt"
  kubectl --context "$CTX" -n lab get events --sort-by=.lastTimestamp | sed "s/$MY_IP/<ALLOWED_IP>/g" >"$RESULTS_DIR/events.txt"
} 2>/dev/null || log "could not collect every evidence listing"
res_set .kubernetes_version_actual "$(terraform -chdir="$TF_DIR" output -json kubernetes_version 2>/dev/null | tr -d '\r' || echo '"unknown"')"
res_set .total_seconds_before_teardown "$(($(now) - SESSION_START))"

if [[ -f "$RESULTS_DIR/results.json" ]]; then
  {
    printf '# %s session summary\n\n' "$CLOUD"
    printf -- '- Region: `%s`\n' "$REGION"
    printf -- '- Requested Kubernetes version: `%s` (actual: `%s`)\n' \
      "$K8S_VERSION" "$(jq -r '.kubernetes_version_actual // "unknown"' "$RESULTS_FILE")"
    printf -- '- Nodes: `%s`\n' "$NODE_DESC"
    printf -- '- Cluster create: `%ss`\n' "$(jq -r '.timing_create_cluster_seconds // "?"' "$RESULTS_FILE")"
    printf -- '- Kubeconfig + API ready: `%ss`\n' "$(jq -r '.timing_kubeconfig_and_api_seconds // "?"' "$RESULTS_FILE")"
    printf -- '- Deploy v1: `%ss`\n' "$(jq -r '.timing_deploy_v1_seconds // "?"' "$RESULTS_FILE")"
    printf -- '- Failed test cases: `%s`\n\n' "$TEST_FAILURES"
    printf '| Case | Status | Seconds | Key observations |\n'
    printf '| --- | --- | ---: | --- |\n'
    jq -r '.cases[] | "| `\(.case)` | \(.status) | \(.seconds) | \(.observations | to_entries | map("\(.key)=\(.value)") | join(", ")) |"' \
      "$RESULTS_DIR/results.json"
  } >"$RESULTS_DIR/summary.md" 2>/dev/null || true
fi

log "Session finished. Teardown and the leftover audit run now."
if (( TEST_FAILURES > 0 )); then
  exit 1
fi
exit 0
