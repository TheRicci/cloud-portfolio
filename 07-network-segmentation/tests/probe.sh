#!/usr/bin/env bash
# One TCP connection attempt. Usage: probe.sh <ipv4 address> <port>
# Prints exactly one word on stdout:
#   open     the connection succeeded
#   refused  the packet arrived and the host answered "no listener"
#   timeout  nothing came back within 3 seconds (something on the path dropped it)
#   other    anything else (for example "network unreachable"); never counts as a pass
# The detail goes to stderr. It runs on the source host (over SSH) or on your machine, and only looks.
set -u

host="${1:-}"
port="${2:-}"
[[ "$host" =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ && "$port" =~ ^[0-9]+$ ]] || {
  echo "usage: $0 <ipv4> <port>" >&2
  echo other
  exit 2
}

if command -v nc >/dev/null 2>&1; then
  out="$(nc -z -v -w 3 "$host" "$port" 2>&1)"
  rc=$?
else
  # Fallback when nc is missing (verify that nc ships with the Ubuntu image).
  out="$(timeout 3 bash -c "exec 3<>/dev/tcp/$host/$port" 2>&1)"
  rc=$?
  [[ $rc -eq 124 ]] && out="timed out"
fi

if [[ $rc -eq 0 ]]; then
  echo open
elif [[ "$out" =~ [Rr]efused ]]; then
  echo refused
elif [[ "$out" =~ [Tt]imed[[:space:]]out || "$out" =~ [Tt]imeout ]]; then
  echo timeout
else
  echo "probe detail: $out" >&2
  echo other
fi
