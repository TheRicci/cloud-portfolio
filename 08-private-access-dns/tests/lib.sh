#!/usr/bin/env bash
# Helpers for the test suite and the drills. Sourced, not run directly.

TESTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$TESTS_DIR/.." && pwd)"
SESSION_DIR="$ROOT/tests/.session"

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

# load_hosts <cloud>: reads tests/.session/<cloud>.hosts, which the session script writes.
# It defines SSH_KEY, JUMP_IP, JUMP_USER, CLIENT_IP, CLIENT_USER and PROBE_ENV.
load_hosts() {
  local f="$SESSION_DIR/$1.hosts"
  [[ -f "$f" ]] || die "no host file for $1 ($f)"
  # shellcheck source=/dev/null
  . "$f"
  RESULT_DIR="${RESULTS_DIR:-$ROOT/tests/results/$1}"
  mkdir -p "$RESULT_DIR"
}

SSH_COMMON=(-o IdentitiesOnly=yes -o BatchMode=yes -o StrictHostKeyChecking=no
  -o UserKnownHostsFile=/dev/null -o LogLevel=ERROR -o ConnectTimeout=10)

# remote <jump|client> <command...>: runs a command on a host. The client is reached through the jump host.
remote() {
  local who=$1
  shift
  if [[ "$who" == jump ]]; then
    ssh -i "$SSH_KEY" "${SSH_COMMON[@]}" "$JUMP_USER@$JUMP_IP" "$@"
  else
    ssh -i "$SSH_KEY" "${SSH_COMMON[@]}" \
      -o "ProxyCommand=ssh -i $SSH_KEY ${SSH_COMMON[*]} -W %h:%p $JUMP_USER@$JUMP_IP" \
      "$CLIENT_USER@$CLIENT_IP" "$@"
  fi
}

# run_probe <cloud> <runner|jump|client> <probe>: prints one word, the class of the outcome.
# A probe script prints exactly one word. Anything else, or a failed login, is "unreachable".
run_probe() {
  local cloud=$1 vantage=$2 probe=$3 dir script out
  dir="${PROBES_DIR:-$TESTS_DIR/probes}/$cloud"
  script="$dir/$probe.sh"
  [[ -f "$script" ]] || die "no probe script $script"
  case "$vantage" in
    runner) out="$(env "${PROBE_ENV_ARRAY[@]}" bash "$script" 2>/dev/null)" ;;
    jump | client) out="$(remote "$vantage" "env $PROBE_ENV bash -s" <"$script" 2>/dev/null)" ;;
    *) die "unknown vantage $vantage" ;;
  esac
  out="$(printf '%s\n' "$out" | tail -n 1 | tr -d '[:space:]')"
  printf '%s\n' "${out:-unreachable}"
}

# probe_env_to_array: turns PROBE_ENV ("A=1 B=2") into the array PROBE_ENV_ARRAY for local runs.
probe_env_to_array() {
  read -r -a PROBE_ENV_ARRAY <<<"$PROBE_ENV"
}

# wait_probe <cloud> <vantage> <probe> <want> <timeout>: polls until the probe prints the wanted word.
wait_probe() {
  local cloud=$1 vantage=$2 probe=$3 want=$4 timeout=$5 start got
  start="$(now)"
  while :; do
    got="$(run_probe "$cloud" "$vantage" "$probe")"
    [[ "$got" == "$want" ]] && return 0
    (( $(now) - start >= timeout )) && return 1
    sleep 5
  done
}

# wait_probe_not <cloud> <vantage> <probe> <unwanted> <timeout>: polls until the probe stops printing the unwanted word.
wait_probe_not() {
  local cloud=$1 vantage=$2 probe=$3 unwanted=$4 timeout=$5 start got
  start="$(now)"
  while :; do
    got="$(run_probe "$cloud" "$vantage" "$probe")"
    [[ "$got" != "$unwanted" ]] && return 0
    (( $(now) - start >= timeout )) && return 1
    sleep 5
  done
}

confirm() {
  local ans
  read -r -p "$1 Type '$2' to continue: " ans
  [[ "$ans" == "$2" ]] || die "not confirmed"
}
