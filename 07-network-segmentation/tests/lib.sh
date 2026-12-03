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

confirm() {
  local ans
  read -r -p "$1 Type '$2' to continue: " ans
  [[ "$ans" == "$2" ]] || die "not confirmed"
}

# load_hosts <cloud>: reads tests/.session/<cloud>.hosts, which the session script writes.
# It defines SSH_KEY, SSH_USER, WEB_PUBLIC, WEB_PRIVATE, APP_IP, DB_IP, MY_IP and the cloud scope
# (REGION and VPC_ID on AWS, RESOURCE_GROUP on Azure). It is the only place the tests learn addresses.
load_hosts() {
  local f="${HOSTS_FILE:-$SESSION_DIR/$1.hosts}"
  [[ -f "$f" ]] || die "no host file for $1 ($f)"
  # shellcheck source=/dev/null
  . "$f"
  RESULT_DIR="${RESULTS_DIR:-$ROOT/tests/results/$1}"
  mkdir -p "$RESULT_DIR"
}

SSH_COMMON=(-o IdentitiesOnly=yes -o BatchMode=yes -o StrictHostKeyChecking=no
  -o UserKnownHostsFile=/dev/null -o LogLevel=ERROR -o ConnectTimeout=10)
# SSH ControlMaster fails on Windows Git Bash / MSYS2; enable it only on POSIX hosts with a short socket path.
case "$(uname -s 2>/dev/null || echo unknown)" in
  MINGW* | MSYS* | CYGWIN*) ;;
  *)
    SSH_COMMON+=(-o ControlMaster=auto -o ControlPersist=60 -o "ControlPath=${TMPDIR:-/tmp}/netlab-ssh-%C")
    ;;
esac

# remote <web|app|db> <command...>: runs a command on a host. App and db are reached through the web host.
# The command's stdin is passed on, so a script can be piped in.
remote() {
  local who=$1 ip
  shift
  case "$who" in
    web)
      ssh -i "$SSH_KEY" "${SSH_COMMON[@]}" "$SSH_USER@$WEB_PUBLIC" "$@"
      ;;
    app | db)
      if [[ "$who" == app ]]; then ip="$APP_IP"; else ip="$DB_IP"; fi
      ssh -i "$SSH_KEY" "${SSH_COMMON[@]}" \
        -o "ProxyCommand=ssh -i \"$SSH_KEY\" ${SSH_COMMON[*]} -W %h:%p $SSH_USER@$WEB_PUBLIC" \
        "$SSH_USER@$ip" "$@"
      ;;
    *) die "unknown host $who" ;;
  esac
}

# addr <name> <from>: the address to use for a target. The runner sees the web host's public address,
# the hosts inside the network see its private one.
addr() {
  case "$1" in
    web)
      if [[ "$2" == runner ]]; then echo "$WEB_PUBLIC"; else echo "$WEB_PRIVATE"; fi
      ;;
    app) echo "$APP_IP" ;;
    db) echo "$DB_IP" ;;
    internet) echo "${INTERNET_IP:-1.1.1.1}" ;;
    *) die "unknown target $1" ;;
  esac
}

# probe_from <runner|web|app|db> <target name> <port>: prints one word, the class of the outcome.
# The probe script prints exactly one word. Anything else, or a failed login, is "unreachable",
# which matches no expectation, so a broken SSH path can never pass as "timeout".
probe_from() {
  local from=$1 target=$2 port=$3 host out
  host="$(addr "$target" "$from")"
  if [[ "$from" == runner ]]; then
    out="$(bash "$TESTS_DIR/probe.sh" "$host" "$port" 2>/dev/null)"
  else
    out="$(remote "$from" "bash -s -- $host $port" <"$TESTS_DIR/probe.sh" 2>/dev/null)"
  fi
  out="$(printf '%s\n' "$out" | tail -n 1 | tr -d '[:space:]')"
  printf '%s\n' "${out:-unreachable}"
}

# wait_row <from> <target> <port> <want> <timeout>: polls one probe until it prints the wanted word.
wait_row() {
  local from=$1 target=$2 port=$3 want=$4 timeout=$5 start
  start="$(now)"
  while :; do
    [[ "$(probe_from "$from" "$target" "$port")" == "$want" ]] && return 0
    (( $(now) - start >= timeout )) && return 1
    sleep 5
  done
}
