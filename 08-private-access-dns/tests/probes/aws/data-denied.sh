#!/usr/bin/env bash
# Tries to read the object the identity is not allowed to read. Prints denied, timeout, ok or other.
export AWS_MAX_ATTEMPTS=1 AWS_PAGER="" AWS_DEFAULT_REGION="${REGION:?}"
out="$(aws s3 cp "s3://${BUCKET:?}/secret/hello.txt" - --cli-connect-timeout 5 --cli-read-timeout 5 2>&1)"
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
