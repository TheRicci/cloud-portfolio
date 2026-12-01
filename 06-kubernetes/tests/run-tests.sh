#!/usr/bin/env bash
# Runs every test case against one cluster. Tests only read the cluster and change the workload
# with kubectl. They never build or deploy anything, and they read no deploy script.
# Usage: tests/run-tests.sh <kubeconfig-context> <result-folder>
#
# The cluster comes from the KUBECONFIG environment variable and the context. Names and time
# limits come from tests/config.env. Exit status is the number of failed cases.
set -uo pipefail

CTX="${1:-}"
OUT="${2:-}"
[[ -n "$CTX" && -n "$OUT" ]] || {
  echo "usage: $0 <kubeconfig-context> <result-folder>" >&2
  exit 255
}

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export CTX
# shellcheck source=lib.sh
. "$HERE/lib.sh"
need kubectl jq curl

mkdir -p "$OUT"
OUT="$(cd "$OUT" && pwd)"
export RESULT_DIR="$OUT"

kc get namespace kube-system >/dev/null 2>&1 || die "cannot reach the cluster with context '$CTX'"

cases_json='[]'
failed=0
for script in "$HERE"/cases/[0-9][0-9]-*.sh; do
  name="$(basename "$script" .sh)"
  start="$(now)"
  bash "$script" >"$OUT/$name.txt" 2>&1
  rc=$?
  secs=$(($(now) - start))
  if [[ "$rc" == 0 ]]; then
    status=pass
  else
    status=fail
    failed=$((failed + 1))
  fi
  printf '%-28s %-4s %4ss\n' "$name" "$status" "$secs"
  observations="$(grep -h '^OBS ' "$OUT/$name.txt" | sed 's/^OBS //' \
    | jq -Rn '[inputs | capture("^(?<k>[^=]+)=(?<v>.*)$")] | map({(.k): .v}) | add // {}')"
  cases_json="$(jq -n --argjson all "$cases_json" --arg name "$name" --arg status "$status" \
    --argjson secs "$secs" --argjson o "$observations" \
    '$all + [{case: $name, status: $status, seconds: $secs, observations: $o}]')"
done

jq -n --argjson cases "$cases_json" --arg ctx "$CTX" --argjson failed "$failed" \
  --arg date "$(date -u +%FT%TZ)" \
  '{context: $ctx, finished_utc: $date, failed: $failed, cases: $cases}' >"$OUT/results.json"

printf '%s case(s) failed\n' "$failed"
exit "$failed"
