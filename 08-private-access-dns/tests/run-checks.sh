#!/usr/bin/env bash
# Runs every row of tests/checks.csv that applies to the cloud and compares the outcome with the expected class.
# Tests only look. They never change the network.
# Usage: tests/run-checks.sh <aws|azure> <phase>
#   Writes checks-<phase>.csv and mismatch-<phase>.txt (lines "id:got") to the results folder.
#   Exit status is the number of mismatching rows.
set -uo pipefail

CLOUD="${1:-}"
PHASE="${2:-}"
[[ ( "$CLOUD" == aws || "$CLOUD" == azure ) && -n "$PHASE" ]] || {
  echo "usage: $0 aws|azure <phase>" >&2
  exit 255
}

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib.sh
. "$HERE/lib.sh"
need ssh curl
python3 -c 'import sys' >/dev/null 2>&1 || python -c 'import sys' >/dev/null 2>&1 || die "missing working python3/python"
load_hosts "$CLOUD"
probe_env_to_array

out_csv="$RESULT_DIR/checks-$PHASE.csv"
out_mis="$RESULT_DIR/mismatch-$PHASE.txt"
echo 'id,vantage,probe,expect,got,result,seconds' >"$out_csv"
: >"$out_mis"

failed=0
total=0
while IFS=, read -r id vantage probe expect clouds _why; do
  [[ "$id" == id ]] && continue
  [[ "$clouds" == both || "$clouds" == "$CLOUD" ]] || continue
  start="$(now)"
  got="$(run_probe "$CLOUD" "$vantage" "$probe")"
  secs=$(($(now) - start))
  total=$((total + 1))
  if [[ "$got" == "$expect" ]]; then
    result=pass
  else
    result=fail
    failed=$((failed + 1))
    echo "$id:$got" >>"$out_mis"
  fi
  echo "$id,$vantage,$probe,$expect,$got,$result,$secs" >>"$out_csv"
  printf '%-3s %-7s %-22s expect=%-8s got=%-11s %s\n' "$id" "$vantage" "$probe" "$expect" "$got" "$result"
done <"$HERE/checks.csv"

sort -n -o "$out_mis" "$out_mis"
printf '%s of %s checks failed (%s)\n' "$failed" "$total" "$PHASE"
exit "$failed"
