#!/usr/bin/env bash
# Reads the allowed object. Prints ok, wrong, timeout, denied or other.
export AWS_MAX_ATTEMPTS=1 AWS_PAGER="" AWS_DEFAULT_REGION="${REGION:?}"
out="$(aws s3 cp "s3://${BUCKET:?}/allowed/hello.txt" - --cli-connect-timeout 5 --cli-read-timeout 5 2>&1)"
rc=$?
if (( rc == 0 )); then
  if [[ "$out" == "private-access-lab" ]]; then echo ok; else echo wrong; fi
elif grep -qiE 'connect timeout|timed out|could not connect to the endpoint' <<<"$out"; then
  echo timeout
elif grep -qiE 'accessdenied|not authorized|forbidden|403' <<<"$out"; then
  echo denied
else
  echo other
fi
