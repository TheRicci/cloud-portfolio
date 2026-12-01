#!/usr/bin/env bash
# Helpers for the test suite. Sourced by run-tests.sh and by every case. Not run directly.

TESTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [[ -z "${TEST_CONFIG_LOADED:-}" ]]; then
  set -a
  # shellcheck source=config.env
  . "$TESTS_DIR/config.env"
  set +a
  TEST_CONFIG_LOADED=1
fi

log() {
  printf '%s %s\n' "$(date -u +%H:%M:%S)" "$*" >&2
}

die() {
  log "ERROR: $*"
  exit 1
}

need() {
  local c
  for c in "$@"; do
    command -v "$c" >/dev/null 2>&1 || die "missing tool: $c"
  done
}

now() {
  date +%s
}

# wait_until <timeout seconds> <interval seconds> <command...>
wait_until() {
  local timeout=$1 interval=$2 start
  shift 2
  start="$(now)"
  until "$@" >/dev/null 2>&1; do
    if (( $(now) - start >= timeout )); then
      return 1
    fi
    sleep "$interval"
  done
}

# ---------------------------------------------------------------- reporting for cases
# A case prints PASS or FAIL lines, may print "OBS key=value" observations, and exits 0 or 1.
obs() {
  printf 'OBS %s=%s\n' "$1" "$2"
}

pass() {
  printf 'PASS %s\n' "$*"
}

fail() {
  printf 'FAIL %s\n' "$*"
  exit 1
}

# ---------------------------------------------------------------- cluster access
: "${CTX:?the runner sets CTX to the kubeconfig context}"

# kubectl in the lab namespace, and kubectl without a namespace
k() { kubectl --context "$CTX" -n "$NAMESPACE" "$@"; }
kc() { kubectl --context "$CTX" "$@"; }

cloud_name() {
  case "$(kc get nodes -o jsonpath='{.items[0].spec.providerID}' 2>/dev/null)" in
    aws:*) echo aws ;;
    azure:*) echo azure ;;
    *) echo unknown ;;
  esac
}

lb_address() {
  k get service "$SERVICE" -o jsonpath='{.status.loadBalancer.ingress[0].hostname}{.status.loadBalancer.ingress[0].ip}' 2>/dev/null
}

has_address() {
  [[ -n "$(lb_address)" ]]
}

# body: what the workload answers through the load balancer, with line breaks removed
body() {
  curl -fsS --max-time 3 "http://$(lb_address)/" 2>/dev/null | tr -d '\r\n'
}

answers() { # answers <text>
  [[ "$(body)" == "$1" ]]
}

ready_replicas() {
  k get deployment "$DEPLOYMENT" -o jsonpath='{.status.readyReplicas}' 2>/dev/null
}

all_replicas_ready() {
  [[ "$(ready_replicas)" == "$EXPECTED_REPLICAS" ]]
}

distinct_nodes() {
  k get pods -l "$APP_LABEL" --field-selector=status.phase=Running \
    -o jsonpath='{range .items[*]}{.spec.nodeName}{"\n"}{end}' | sort -u | grep -c .
}

# ---------------------------------------------------------------- load loop
# start_load <file> sends one request every REQUEST_INTERVAL seconds through the load balancer
# and appends "<epoch seconds> <http code>" to the file. Code 000 means no answer.
LOAD_PID=""
start_load() {
  local addr file=$1
  addr="$(lb_address)"
  : >"$file"
  (
    while :; do
      code="$(curl -s -o /dev/null -w '%{http_code}' --max-time 2 "http://$addr/")"
      printf '%s %s\n' "$(date +%s)" "${code:-000}" >>"$file"
      sleep "$REQUEST_INTERVAL"
    done
  ) &
  LOAD_PID=$!
}

stop_load() {
  if [[ -n "$LOAD_PID" ]]; then
    kill "$LOAD_PID" 2>/dev/null || true
    wait "$LOAD_PID" 2>/dev/null || true
    LOAD_PID=""
  fi
}

load_total() { grep -c . "$1" || true; }
load_failed() { awk '$2 != 200' "$1" | grep -c . || true; }
