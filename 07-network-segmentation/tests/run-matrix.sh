#!/usr/bin/env bash
# Runs every row of the reachability matrix, then the public-address check, and compares each result
# with what is expected. The tests only look. They never change the network.
# Usage: tests/run-matrix.sh <aws|azure> <phase>
#   Writes matrix-<phase>.csv and mismatch-<phase>.txt (lines "id:got", plus "public-addresses:fail").
#   Exit status is the number of failing rows plus failing checks.
# Test hooks: MATRIX_FILE (another CSV), HOSTS_FILE (another host file), SKIP_CHECKS=1.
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
need ssh
load_hosts "$CLOUD"

matrix="${MATRIX_FILE:-$HERE/matrix.csv}"
out_csv="$RESULT_DIR/matrix-$PHASE.csv"
out_mis="$RESULT_DIR/mismatch-$PHASE.txt"
echo 'id,source,destination,port,expected,got,result,seconds' >"$out_csv"
: >"$out_mis"

failed=0
total=0
while IFS=, read -r id from to port expect _why; do
  [[ "$id" == id ]] && continue
  start="$(now)"
  got="$(probe_from "$from" "$to" "$port")"
  secs=$(($(now) - start))
  total=$((total + 1))
  if [[ "$got" == "$expect" ]]; then
    result=pass
  else
    result=fail
    failed=$((failed + 1))
    echo "$id:$got" >>"$out_mis"
  fi
  echo "$id,$from,$to,$port,$expect,$got,$result,$secs" >>"$out_csv"
  printf '%-3s %-6s -> %-8s %-5s expect=%-8s got=%-11s %s\n' "$id" "$from" "$to" "$port" "$expect" "$got" "$result"
done <"$matrix"

checks_failed=0
if [[ "${SKIP_CHECKS:-0}" != 1 ]]; then
  if "$HERE/checks/public-addresses.sh" "$CLOUD"; then
    echo "check public-addresses: pass"
  else
    echo "check public-addresses: fail"
    echo "public-addresses:fail" >>"$out_mis"
    checks_failed=1
  fi
fi

sort -o "$out_mis" "$out_mis"
printf '%s of %s rows failed, %s check(s) failed (%s)\n' "$failed" "$total" "$checks_failed" "$PHASE"
exit $((failed + checks_failed))
