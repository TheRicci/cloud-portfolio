#!/usr/bin/env bash
# Removes everything a session created, in the order that works, then audits for leftovers.
# Safe to run twice, and it works when some or all of the resources are already gone.
# Usage: tests/teardown.sh aws|azure
#
# Order matters: the drills create things Terraform does not know about (a rule, a network ACL, a route,
# an Elastic IP or public IP). Each drill's restore puts its change back first, so terraform destroy
# finds the network exactly as Terraform built it.
set -uo pipefail
CLOUD="${1:-}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib.sh
. "$HERE/lib.sh"

[[ "$CLOUD" == aws || "$CLOUD" == azure ]] || die "usage: $0 aws|azure"
SESSION_ENV="$SESSION_DIR/$CLOUD.env"
[[ -f "$SESSION_ENV" ]] || die "no session file for $CLOUD on this machine; destroy from the console and run audit-leftovers.sh"

# shellcheck source=/dev/null
. "$SESSION_ENV"
if [[ "$CLOUD" == azure ]]; then
  ARM_SUBSCRIPTION_ID="$(az account show --query id -o tsv)"
  export ARM_SUBSCRIPTION_ID
fi

# 1. Restore every drill, if the host and output files still exist.
if [[ -f "$SESSION_DIR/$CLOUD.hosts" && -f "$SESSION_DIR/$CLOUD.tfout.json" ]]; then
  for script in "$ROOT"/drills/*-"$CLOUD".sh; do
    log "Restoring $(basename "$script")"
    "$script" restore || log "restore reported a problem: $(basename "$script")"
  done
else
  log "No host or output file: skipping the drill restores"
fi

# 2. Destroy. If it fails on a dependency, read the error, remove the named thing and run this again.
terraform -chdir="$ROOT/$CLOUD" destroy -auto-approve -input=false || log "terraform destroy reported errors"

# 3. Remove local session files.
rm -f "$ROOT/$CLOUD/tfplan" "$SESSION_DIR/$CLOUD.hosts" "$SESSION_DIR/$CLOUD.tfout.json" "$SESSION_DIR/$CLOUD.key" "$SESSION_DIR/$CLOUD.key.pub" "$SESSION_DIR/$CLOUD"-*.touched "$SESSION_DIR"/ssh-*

# 4. Audit.
if [[ "$CLOUD" == aws ]]; then
  # shellcheck disable=SC2154  # TF_VAR_* come from the sourced session file
  REGION="${TF_VAR_region:?}" "$HERE/audit-leftovers.sh" aws
else
  "$HERE/audit-leftovers.sh" azure
fi
