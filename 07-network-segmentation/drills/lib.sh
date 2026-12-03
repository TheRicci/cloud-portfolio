#!/usr/bin/env bash
# Shared by the drill scripts. A drill script sets CLOUD and DRILL, sources this file, defines
# drill_break, drill_diagnose and drill_restore, and then calls drill_main "$@".
# Drills change things, and only through their own scripts. Every restore finds what the drill
# created by tag, name or description, so it is safe to run twice and works after a crash.
set -uo pipefail

DRILLS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../tests/lib.sh
. "$DRILLS_DIR/../tests/lib.sh"
need jq ssh bash
load_hosts "${CLOUD:?}"

TFOUT="$SESSION_DIR/$CLOUD.tfout.json"
[[ -f "$TFOUT" ]] || die "no Terraform outputs saved at $TFOUT"

# tfo <output name>: one Terraform output value
tfo() {
  jq -r --arg k "$1" '.[$k].value' "$TFOUT"
}

# shellcheck disable=SC2034  # used by the scripts that source this file
DIAG="$RESULT_DIR/diag-${DRILL:?}.txt"
TOUCHED="$SESSION_DIR/$CLOUD-$DRILL.touched"

# touched <text>: records an ID the drill created, for the evidence trail. Restore does not depend on it.
touched() {
  echo "$*" >>"$TOUCHED"
}

# outside <ip> <port>: one probe from your machine
outside() {
  bash "$TESTS_DIR/probe.sh" "$1" "$2" 2>/dev/null
}

# wait_outside <ip> <port> <want> <timeout>
wait_outside() {
  local start
  start="$(now)"
  while :; do
    [[ "$(outside "$1" "$2")" == "$3" ]] && return 0
    (( $(now) - start >= $4 )) && return 1
    sleep 5
  done
}

# ra_enabled: the AWS Reachability Analyzer costs $0.10 per analysis. REACHABILITY_ANALYZER=off skips it.
ra_enabled() {
  [[ "${REACHABILITY_ANALYZER:-on}" != off ]]
}

# ra_run <source id> <destination eni> <port> <output file> [source ip]: one analysis, deleted straight after.
# Sets RA_FOUND to true, false or unknown. Both the path and the analysis are tagged project=net-lab and
# deleted before returning, so the audit has nothing to find.
ra_run() {
  local src=$1 dst=$2 port=$3 out=$4 src_ip=${5:-} path analysis status
  local -a extra=()
  [[ -n "$src_ip" ]] && extra=(--source-ip "$src_ip")
  RA_FOUND=unknown
  path="$(aws ec2 create-network-insights-path --region "$REGION" --source "$src" --destination "$dst" \
    --protocol tcp --destination-port "$port" "${extra[@]}" \
    --tag-specifications 'ResourceType=network-insights-path,Tags=[{Key=project,Value=net-lab}]' \
    --query NetworkInsightsPath.NetworkInsightsPathId --output text)" || return 1
  if analysis="$(aws ec2 start-network-insights-analysis --region "$REGION" --network-insights-path-id "$path" \
    --tag-specifications 'ResourceType=network-insights-analysis,Tags=[{Key=project,Value=net-lab}]' \
    --query NetworkInsightsAnalysis.NetworkInsightsAnalysisId --output text)"; then
    for _ in $(seq 1 60); do
      status="$(aws ec2 describe-network-insights-analyses --region "$REGION" --network-insights-analysis-ids "$analysis" \
        --query 'NetworkInsightsAnalyses[0].Status' --output text)"
      [[ "$status" == running ]] || break
      sleep 5
    done
    aws ec2 describe-network-insights-analyses --region "$REGION" --network-insights-analysis-ids "$analysis" --output json >"$out"
    RA_FOUND="$(jq -r '.NetworkInsightsAnalyses[0].NetworkPathFound' "$out")"
    aws ec2 delete-network-insights-analysis --region "$REGION" --network-insights-analysis-id "$analysis" >/dev/null || true
  fi
  aws ec2 delete-network-insights-path --region "$REGION" --network-insights-path-id "$path" >/dev/null || true
  [[ "$RA_FOUND" != unknown ]]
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
