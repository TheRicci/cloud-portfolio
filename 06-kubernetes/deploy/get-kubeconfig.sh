#!/usr/bin/env bash
# Writes a dedicated kubeconfig for the cluster Terraform just created and prints its path.
# Usage: deploy/get-kubeconfig.sh aws|azure
#
# The file lives in <project>/.kube/<cloud>.config (git-ignored) and the context is named
# k8s-lab-<cloud>. Your own ~/.kube/config is never read or changed.
set -euo pipefail

CLOUD="${1:-}"
[[ "$CLOUD" == aws || "$CLOUD" == azure ]] || {
  echo "usage: $0 aws|azure" >&2
  exit 2
}

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$HERE/.." && pwd)"
# shellcheck source=lib.sh
. "$HERE/lib.sh"

KCFG="$ROOT/.kube/$CLOUD.config"
mkdir -p "$ROOT/.kube"
chmod 700 "$ROOT/.kube"
rm -f "$KCFG"

tfout() { terraform -chdir="$ROOT/$CLOUD" output -raw "$1" | tr -d '\r'; }

case "$CLOUD" in
  aws)
    need aws terraform
    aws eks update-kubeconfig --name "$(tfout cluster_name)" --region "$(tfout region)" \
      --kubeconfig "$KCFG" --alias k8s-lab-aws >&2
    ;;
  azure)
    need az terraform
    az aks get-credentials --resource-group "$(tfout resource_group)" --name "$(tfout cluster_name)" \
      --file "$KCFG" --context k8s-lab-azure --overwrite-existing >&2
    ;;
esac

chmod 600 "$KCFG"
log "kubeconfig written to $KCFG (context k8s-lab-$CLOUD)"
echo "$KCFG"
