#!/usr/bin/env bash
# Calls STS from the host. Prints ok, timeout, denied or other.
export AWS_MAX_ATTEMPTS=1 AWS_PAGER="" AWS_DEFAULT_REGION="${REGION:?}" AWS_STS_REGIONAL_ENDPOINTS=regional
out="$(aws sts get-caller-identity --cli-connect-timeout 5 --cli-read-timeout 5 2>&1)"
rc=$?
if (( rc == 0 )); then
  echo ok
elif grep -qiE 'connect timeout|timed out|could not connect to the endpoint' <<<"$out"; then
  echo timeout
elif grep -qiE 'accessdenied|not authorized|forbidden|403' <<<"$out"; then
  echo denied
else
  echo other
fi
