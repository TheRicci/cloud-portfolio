#!/usr/bin/env bash
# Runs ON THE JUMP HOST (the session script sends it over SSH). Writes the two test blobs through the
# private endpoint, using the jump host's managed identity. Terraform cannot do this itself,
# because the storage account's public network access is off and this machine is outside.
# Needs ACCT in the environment. Exit 0 only if both blobs were created.
tok="$(curl -s --max-time 5 -H 'Metadata:true' 'http://169.254.169.254/metadata/identity/oauth2/token?api-version=2018-02-01&resource=https%3A%2F%2Fstorage.azure.com%2F' \
  | python3 -c 'import sys,json; print(json.load(sys.stdin)["access_token"])' 2>/dev/null)"
[[ -n "$tok" ]] || { echo "no token from the identity service" >&2; exit 1; }

put() { # put <container/blob> <text>: prints the HTTP status
  curl -sS -o /dev/null -w '%{http_code}' --max-time 15 -X PUT \
    -H "Authorization: Bearer $tok" -H 'x-ms-version: 2023-11-03' \
    -H 'x-ms-blob-type: BlockBlob' -H 'Content-Type: text/plain' \
    --data-binary "$2" "https://${ACCT:?}.blob.core.windows.net/$1"
}

[[ "$(put allowed/hello.txt private-access-lab)" == 201 ]] || exit 1
[[ "$(put secret/hello.txt not-for-the-client)" == 201 ]] || exit 1
echo seeded
