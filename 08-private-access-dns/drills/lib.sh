#!/usr/bin/env bash
# Shared by the drill scripts. A drill script sets CLOUD and DRILL, sources this file, defines
# drill_break, drill_diagnose and drill_restore, and then calls drill_main "$@".
set -uo pipefail

DRILLS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../tests/lib.sh
. "$DRILLS_DIR/../tests/lib.sh"
need jq ssh python3
load_hosts "${CLOUD:?}"
probe_env_to_array

TFOUT="$SESSION_DIR/$CLOUD.tfout.json"
[[ -f "$TFOUT" ]] || die "no Terraform outputs saved at $TFOUT"

# tfo <output name>: one Terraform output value
tfo() {
  jq -r --arg k "$1" '.[$k].value' "$TFOUT"
}

# shellcheck disable=SC2034  # used by the scripts that source this file
DIAG="$RESULT_DIR/diag-${DRILL:?}.txt"

# resolve_on <jump|client> <name>: what the host's resolver answers
resolve_on() {
  remote "$1" "python3 -c 'import socket,sys; print(socket.getaddrinfo(sys.argv[1], None, socket.AF_INET)[0][4][0])' $2" 2>/dev/null || echo "no answer"
}

drill_main() {
  case "${1:-}" in
    break) drill_break ;;
    diagnose) drill_diagnose ;;
    restore) drill_restore ;;
    *)
      echo "usage: $0 break|diagnose|restore" >&2
      exit 2
      ;;
  esac
}
