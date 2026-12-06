#!/usr/bin/env bash
# Reads the allowed blob. Prints ok, wrong, timeout, nodns, denied, notoken or other.
acct="${ACCT:?}"
tok="$(curl -s --max-time 5 -H 'Metadata:true' 'http://169.254.169.254/metadata/identity/oauth2/token?api-version=2018-02-01&resource=https%3A%2F%2Fstorage.azure.com%2F' \
  | python3 -c 'import sys,json; print(json.load(sys.stdin)["access_token"])' 2>/dev/null)"
if [[ -z "$tok" ]]; then
  echo notoken
  exit 0
fi
body="$(mktemp)"
trap 'rm -f "$body"' EXIT
code="$(curl -s -o "$body" -w '%{http_code}' --max-time 8 \
  -H "Authorization: Bearer $tok" -H 'x-ms-version: 2023-11-03' \
  "https://$acct.blob.core.windows.net/allowed/hello.txt")"
rc=$?
if (( rc == 28 )); then
  echo timeout
elif (( rc == 6 )); then
  echo nodns
elif (( rc == 7 )); then
  echo refused
elif (( rc != 0 )); then
  echo other
elif [[ "$code" == 401 || "$code" == 403 ]]; then
  echo denied
elif [[ "$code" == 200 ]]; then
  if [[ "$(tr -d "\r\n" <"$body")" == "private-access-lab" ]]; then echo ok; else echo wrong; fi
else
  echo other
fi
