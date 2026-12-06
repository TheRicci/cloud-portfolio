#!/usr/bin/env bash
# One full session on one cloud: create, check, break on purpose, diagnose, repair, tear down.
# Usage: ./session.sh aws|azure
#
# Environment:
#   REGION      required. AWS region, or Azure location.
#   SSH_KEY     optional. Private key path (needs .pub too). If unset, generates an ephemeral key in tests/.session/.
#   TF_INIT_ARGS optional. Extra arguments for terraform init (for example -backend-config=...).
#   MAX_SESSION_SECONDS optional. Hard limit before the drills are skipped. Default 3600.
#
# This script only calls the other scripts and records results. The teardown runs on every exit.
set -euo pipefail

CLOUD="${1:-}"
if [[ "$CLOUD" != aws && "$CLOUD" != azure ]]; then
  echo "usage: $0 aws|azure" >&2
  exit 2
fi

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=tests/lib.sh
. "$HERE/tests/lib.sh"

RESULTS_DIR="$ROOT/tests/results/$CLOUD"
export RESULTS_DIR
mkdir -p "$RESULTS_DIR" "$SESSION_DIR"
LOG_FILE="$RESULTS_DIR/session-log.md"
RESULTS_FILE="$RESULTS_DIR/session.json"
: >"$LOG_FILE"
echo '{}' >"$RESULTS_FILE"

log() {
  printf '%s %s\n' "$(date -u +%H:%M:%S)" "$*" | tee -a "$LOG_FILE" >&2
}

res_set() { # res_set <jq path> <json value>
  local tmp
  tmp="$(mktemp)"
  jq --argjson v "$2" "$1 = \$v" "$RESULTS_FILE" >"$tmp" && mv "$tmp" "$RESULTS_FILE"
}

FAILURES=0
APPLIED=0
SESSION_START="$(now)"
MAX_SESSION_SECONDS="${MAX_SESSION_SECONDS:-3600}"
DRILLS=(dns-off path-gone firewall)

fail() {
  log "FAIL: $*"
  FAILURES=$((FAILURES + 1))
}

ok() {
  log "PASS: $*"
}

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

# wait_green <phase> <timeout>: runs all checks again and again until every one passes.
wait_green() {
  local phase=$1 timeout=$2 start
  start="$(now)"
  until "$ROOT/tests/run-checks.sh" "$CLOUD" "$phase" >>"$LOG_FILE" 2>&1; do
    (( $(now) - start >= timeout )) && return 1
    sleep 10
  done
}

# ---------------------------------------------------------------- 1. preflight
: "${REGION:?set REGION to the cloud region you will use}"
need terraform ssh ssh-keygen jq curl bash
python3 -c 'import sys' >/dev/null 2>&1 || python -c 'import sys' >/dev/null 2>&1 || die "missing working python3/python"
if [[ -z "${SSH_KEY:-}" ]]; then
  SSH_KEY="$SESSION_DIR/$CLOUD.key"
  rm -f "$SSH_KEY" "$SSH_KEY.pub"
  ssh-keygen -t ed25519 -N "" -C "pa-lab-$CLOUD" -f "$SSH_KEY" -q
  chmod 600 "$SSH_KEY"
  log "Generated ephemeral SSH key at $SSH_KEY"
else
  [[ -f "$SSH_KEY" && -f "$SSH_KEY.pub" ]] || die "need $SSH_KEY and $SSH_KEY.pub"
  if ! ssh-keygen -y -P "" -f "$SSH_KEY" >/dev/null 2>&1; then
    key_pub="$(awk '{print $2}' "$SSH_KEY.pub")"
    if [[ -z "${SSH_AUTH_SOCK:-}" ]] || ! ssh-add -L 2>/dev/null | grep -Fq "$key_pub"; then
      die "$SSH_KEY has a passphrase and is not loaded in ssh-agent. Run: eval \"\$(ssh-agent -s)\" && ssh-add \"$SSH_KEY\""
    fi
  fi
fi
case "$CLOUD" in
  aws)
    need aws
    aws sts get-caller-identity >/dev/null 2>&1 || die "AWS credentials are not working"
    COST_NOTE="about \$0.05 per hour (two small VMs, one interface endpoint at \$0.01 per hour, one public IPv4 address). Unverified."
    ;;
  azure)
    need az
    az account show >/dev/null 2>&1 || die "run az login first"
    ARM_SUBSCRIPTION_ID="$(az account show --query id -o tsv)"
    export ARM_SUBSCRIPTION_ID
    for ns in Microsoft.Network Microsoft.Compute Microsoft.Storage; do
      [[ "$(az provider show --namespace "$ns" --query registrationState -o tsv 2>/dev/null)" == Registered ]] \
        || die "resource provider $ns is not registered. Run: az provider register --namespace $ns"
    done
    COST_NOTE="about \$0.06 per hour (two small VMs, one private endpoint, one private DNS zone, one public IP). Unverified."
    ;;
esac

# ---------------------------------------------------------------- 2. guardrails
log "Cloud: $CLOUD   Region: $REGION"
log "Estimated cost: $COST_NOTE"
log "Hard time limit: $((MAX_SESSION_SECONDS / 60)) minutes."
confirm "Have you created a budget alert on this cloud?" yes

MY_IP="$(curl -4 -fsS https://checkip.amazonaws.com | tr -d '[:space:]')"
[[ "$MY_IP" =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ ]] || die "could not detect your public IPv4 address"
SESSION_ID="s$(date +%m%d%H%M)"

export TF_VAR_session_id="$SESSION_ID"
export TF_VAR_allowed_cidr="$MY_IP/32"
export TF_VAR_ssh_public_key
TF_VAR_ssh_public_key="$(cat "$SSH_KEY.pub")"
if [[ "$CLOUD" == aws ]]; then
  export TF_VAR_region="$REGION"
  SAVED_VARS=(TF_VAR_region TF_VAR_session_id TF_VAR_allowed_cidr TF_VAR_ssh_public_key)
else
  export TF_VAR_location="$REGION"
  SAVED_VARS=(TF_VAR_location TF_VAR_session_id TF_VAR_allowed_cidr TF_VAR_ssh_public_key)
fi

# Saved so teardown.sh can run later from the same machine. Git-ignored. Not secret, but personal.
{
  for v in "${SAVED_VARS[@]}"; do
    printf 'export %s=%q\n' "$v" "${!v}"
  done
} >"$SESSION_DIR/$CLOUD.env"

res_set .meta "$(jq -n --arg cloud "$CLOUD" --arg sid "$SESSION_ID" --arg region "$REGION" --arg date "$(date -u +%FT%TZ)" \
  '{cloud: $cloud, session_id: $sid, region: $region, started_utc: $date}')"

# ---------------------------------------------------------------- 3. plan, go-ahead, create
TF_DIR="$ROOT/$CLOUD"
read -r -a INIT_ARGS <<<"${TF_INIT_ARGS:-}"
terraform -chdir="$TF_DIR" init -input=false "${INIT_ARGS[@]}"
terraform -chdir="$TF_DIR" plan -input=false -out=tfplan | tail -n 40
confirm "Review the plan above. This creates billable resources." "apply $CLOUD"

trap on_exit EXIT
trap 'exit 130' INT TERM
APPLIED=1 # set before apply so a half-finished apply is still cleaned up

T="$(now)"
terraform -chdir="$TF_DIR" apply -input=false tfplan | tail -n 15
res_set .timing_create_seconds "$(($(now) - T))"
terraform -chdir="$TF_DIR" output -json >"$SESSION_DIR/$CLOUD.tfout.json"

tfo() { jq -r --arg k "$1" '.[$k].value' "$SESSION_DIR/$CLOUD.tfout.json"; }

# Hosts file: names to addresses, plus the variables the probes need.
if [[ "$CLOUD" == aws ]]; then
  PROBE_ENV="REGION=$(tfo region) BUCKET=$(tfo bucket)"
else
  PROBE_ENV="ACCT=$(tfo storage_account)"
fi
[[ "$PROBE_ENV" =~ ^[A-Za-z0-9._=\ -]+$ ]] || die "unexpected characters in the probe settings"
{
  printf 'SSH_KEY=%q\n' "$SSH_KEY"
  printf 'JUMP_IP=%q\n' "$(tfo jump_public_ip)"
  printf 'JUMP_USER=%q\n' "$(tfo ssh_user)"
  printf 'CLIENT_IP=%q\n' "$(tfo client_private_ip)"
  printf 'CLIENT_USER=%q\n' "$(tfo ssh_user)"
  printf 'PROBE_ENV=%q\n' "$PROBE_ENV"
} >"$SESSION_DIR/$CLOUD.hosts"
load_hosts "$CLOUD"
probe_env_to_array

log "Waiting for SSH and cloud-init on the jump host and the private host"
wait_until 600 10 remote jump true || die "SSH to the jump host never worked"
wait_until 600 10 remote client true || die "SSH to the private host (through the jump host) never worked"
remote jump 'cloud-init status --wait' >/dev/null 2>&1 || log "note: cloud-init status reported a problem on the jump host"
remote client 'cloud-init status --wait' >/dev/null 2>&1 || log "note: cloud-init status reported a problem on the private host"

if [[ "$CLOUD" == azure ]]; then
  log "Seeding the two test blobs through the private endpoint (waits for the role assignment to take effect)"
  seeded() { remote jump "env $PROBE_ENV bash -s" <"$ROOT/deploy/seed-azure.sh"; }
  wait_until 600 15 seeded || die "could not seed the blobs; check the jump host's role assignment and the private DNS"
fi

# ---------------------------------------------------------------- 4. baseline
log "Baseline: every check must pass before any drill (waits for roles and DNS to settle)"
T="$(now)"
if wait_green baseline 600; then
  ok "baseline is fully green"
  res_set .baseline_green_after_seconds "$(($(now) - T))"
else
  "$ROOT/tests/run-checks.sh" "$CLOUD" baseline >>"$LOG_FILE" 2>&1 || true
  fail "baseline never turned fully green; see checks-baseline.csv. Drills would prove nothing, so they are skipped"
  exit 1
fi

# ---------------------------------------------------------------- 5. drills
for d in "${DRILLS[@]}"; do
  if over_time; then
    fail "hard time limit passed: drill $d skipped"
    continue
  fi
  script="$ROOT/drills/$d-$CLOUD.sh"
  expected="$ROOT/drills/expected/$d-$CLOUD.txt"
  caught=false diagnosed=false restored=false
  log "Drill $d: break"
  if "$script" break; then
    "$ROOT/tests/run-checks.sh" "$CLOUD" "drill-$d" >>"$LOG_FILE" 2>&1 || true
    if diff <(sort -n "$expected") <(sort -n "$RESULTS_DIR/mismatch-drill-$d.txt") >"$RESULTS_DIR/diff-drill-$d.txt"; then
      caught=true
      ok "drill $d: the checks caught exactly the expected rows"
    else
      fail "drill $d: the failing checks differ from the expected set; see diff-drill-$d.txt"
    fi
    if "$script" diagnose; then
      diagnosed=true
      ok "drill $d: the diagnosis names the cause (diag-$d.txt)"
    else
      fail "drill $d: the diagnosis did not show the expected cause; see diag-$d.txt"
    fi
  else
    fail "drill $d: the break did not take effect"
  fi
  log "Drill $d: restore"
  if "$script" restore && wait_green "after-$d" 300; then
    restored=true
    ok "drill $d: restored and every check passes again"
  else
    fail "drill $d: not fully restored; teardown will try again"
  fi
  res_set ".drills[\"$d\"]" "$(jq -n --argjson c "$caught" --argjson g "$diagnosed" --argjson r "$restored" \
    '{caught_exactly: $c, diagnosed: $g, restored_green: $r}')"
done

# ---------------------------------------------------------------- 6. evidence
res_set .failures "$FAILURES"
res_set .total_seconds_before_teardown "$(($(now) - SESSION_START))"
log "Session finished with $FAILURES failure(s). Teardown and the leftover audit run now."
(( FAILURES == 0 )) || exit 1
