#!/bin/bash

# Sifnode Deployment CLI Wrapper
# Usage: ./deploy.sh --provider [aws|azure] --action [plan|apply|destroy]

set -e

PROVIDER=""
ACTION=""
CLUSTER_NAME="sifnode-cluster"

while [[ "$#" -gt 0 ]]; do
    case $1 in
        --provider) PROVIDER="$2"; shift ;;
        --action) ACTION="$2"; shift ;;
        --name) CLUSTER_NAME="$2"; shift ;;
        *) echo "Unknown parameter passed: $1"; exit 1 ;;
    esac
    shift
done

if [[ -z "$PROVIDER" || -z "$ACTION" ]]; then
    echo "Error: --provider and --action are required."
    echo "Usage: ./deploy.sh --provider [aws|azure] --action [plan|apply|destroy]"
    exit 1
fi

TF_DIR="./deploy/terraform/providers/$PROVIDER"

if [ ! -d "$TF_DIR" ]; then
    echo "Error: Provider directory $TF_DIR does not exist."
    exit 1
fi

echo "Initializing Terraform for $PROVIDER..."
cd "$TF_DIR"
terraform init

case $ACTION in
    plan)
        terraform plan -var="cluster_name=$CLUSTER_NAME"
        ;;
    apply)
        terraform apply -var="cluster_name=$CLUSTER_NAME" -auto-approve
        # Post-apply: Update kubeconfig
        if [ "$PROVIDER" == "azure" ]; then
            RG_NAME=$(terraform output -raw resource_group_name)
            az aks get-credentials --resource-group "$RG_NAME" --name "$CLUSTER_NAME" --overwrite-existing
        elif [ "$PROVIDER" == "aws" ]; then
            aws eks update-kubeconfig --name "$CLUSTER_NAME"
        fi
        echo "Deployment complete. Context switched to $CLUSTER_NAME."
        ;;
    destroy)
        terraform destroy -var="cluster_name=$CLUSTER_NAME" -auto-approve
        ;;
    *)
        echo "Invalid action: $ACTION. Use plan, apply, or destroy."
        exit 1
        ;;
esac
