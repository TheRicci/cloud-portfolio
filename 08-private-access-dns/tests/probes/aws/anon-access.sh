#!/usr/bin/env bash
# Runs on your machine. Asks for the object without credentials. Prints denied, ok, timeout, nodns or other.
url="https://${BUCKET:?}.s3.${REGION:?}.amazonaws.com/allowed/hello.txt"
code="$(curl -s -o /dev/null -w '%{http_code}' --max-time 8 "$url")"
rc=$?
if (( rc == 28 )); then
  echo timeout
elif (( rc == 6 )); then
  echo nodns
elif (( rc != 0 )); then
  echo other
elif [[ "$code" == 403 || "$code" == 401 ]]; then
  echo denied
elif [[ "$code" == 200 ]]; then
  echo ok
else
  echo other
fi
