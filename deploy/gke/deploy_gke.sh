#!/usr/bin/env bash
#
# High-level wrapper for deploying sifnode to Google Kubernetes Engine.
#
# The heavy lifting lives in the rake tasks (deploy/rake) and the terraform
# provider (deploy/terraform/providers/gcp); this script wires them together
# and gives a single entry point for the common lifecycle operations.
#
# Usage:
#   ./deploy_gke.sh <command> <chainnet>
#
# Commands:
#   create    scaffold the cluster config, provision GKE and fetch kubeconfig
#   deploy    deploy the sifnode helm chart onto the cluster
#   update    helm-upgrade the sifnode release in place
#   status    show cluster nodes and sifnode workload status
#   destroy   delete the sifnode release, then the GKE cluster
#
# Environment (all optional):
#   SIFNODE_NAMESPACE   kubernetes namespace      (default: sifnode)
#   SIFNODE_IMAGE       node image repository     (default: sifchain/sifnoded)
#   SIFNODE_IMAGE_TAG   node image tag            (default: testnet)
#   SIFNODE_MONIKER     node moniker              (default: sifnode-gcp)
#   SIFNODE_MNEMONIC    node mnemonic             (default: "")
#
set -euo pipefail

PROVIDER="gcp"
COMMAND="${1:-}"
CHAINNET="${2:-}"
NAMESPACE="${SIFNODE_NAMESPACE:-sifnode}"
IMAGE="${SIFNODE_IMAGE:-sifchain/sifnoded}"
IMAGE_TAG="${SIFNODE_IMAGE_TAG:-testnet}"
MONIKER="${SIFNODE_MONIKER:-sifnode-gcp}"
MNEMONIC="${SIFNODE_MNEMONIC:-}"

usage() {
  sed -n '3,22p' "$0" | sed 's/^# \{0,1\}//'
  exit 1
}

[[ -n "$COMMAND" && -n "$CHAINNET" ]] || usage

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
LIVE_DIR="$REPO_ROOT/.live/sifchain-${PROVIDER}-${CHAINNET}"
KUBECONFIG_FILE="$LIVE_DIR/kubeconfig_sifchain-${PROVIDER}-${CHAINNET}"
HELM_VALUES="$REPO_ROOT/deploy/helm/sifnode/values_${PROVIDER}.yaml"

export KUBECONFIG="$KUBECONFIG_FILE"

rake_task() {
  (cd "$REPO_ROOT" && rake "$@")
}

sifnode_helm_args() {
  # Shared helm argument set for deploy/update
  echo "-f $HELM_VALUES \
    --set sifnode.env.chainnet=$CHAINNET \
    --set sifnode.env.moniker=$MONIKER \
    --set sifnode.env.mnemonic=$MNEMONIC \
    --set image.repository=$IMAGE \
    --set image.tag=$IMAGE_TAG"
}

case "$COMMAND" in
  create)
    echo "==> Scaffolding cluster config for sifchain-${PROVIDER}-${CHAINNET}"
    rake_task "cluster:scaffold[$CHAINNET,$PROVIDER]"
    echo "==> Provisioning GKE cluster"
    rake_task "cluster:deploy[$CHAINNET,$PROVIDER]"
    echo "==> Cluster ready. Deploy sifnode with: $0 deploy $CHAINNET"
    ;;
  deploy)
    echo "==> Deploying sifnode to $CHAINNET (namespace: $NAMESPACE)"
    rake_task "cluster:sifnode:deploy:standalone[$CHAINNET,$PROVIDER,$NAMESPACE,$IMAGE,$IMAGE_TAG,$MONIKER,$MNEMONIC]"
    ;;
  update)
    echo "==> Helm-upgrading sifnode in place"
    # shellcheck disable=SC2086
    helm upgrade sifnode "$REPO_ROOT/deploy/helm/sifnode" \
      --install -n "$NAMESPACE" --create-namespace \
      $(sifnode_helm_args)
    ;;
  status)
    echo "==> Terraform outputs"
    (cd "$LIVE_DIR" && terraform output) || echo "    (no terraform state in $LIVE_DIR)"
    echo
    echo "==> Cluster nodes"
    kubectl get nodes -o wide
    echo
    echo "==> Sifnode workload"
    kubectl -n "$NAMESPACE" get pods,svc,pvc
    ;;
  destroy)
    echo "==> Removing sifnode release"
    helm uninstall sifnode -n "$NAMESPACE" || true
    echo "==> Destroying GKE cluster"
    rake_task "cluster:destroy[$CHAINNET,$PROVIDER]"
    ;;
  *)
    usage
    ;;
esac