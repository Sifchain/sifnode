# Deploying Sifnode to Azure Kubernetes Service (AKS)

This guide provides instructions on how to deploy a Sifnode validator or full node on Azure using Terraform and Helm.

## Prerequisites

1.  **Azure CLI**: [Install Azure CLI](https://docs.microsoft.com/en-us/cli/azure/install-azure-cli).
2.  **Terraform**: [Install Terraform](https://learn.hashicorp.com/tutorials/terraform/install-cli).
3.  **kubectl**: [Install kubectl](https://kubernetes.io/docs/tasks/tools/).
4.  **Helm**: [Install Helm](https://helm.sh/docs/intro/install/).

## Step 1: Authentication

Login to your Azure account:

```bash
az login
```

If you have multiple subscriptions, set the active one:

```bash
az account set --subscription "Your-Subscription-ID"
```

## Step 2: Infrastructure Provisioning

Use the provided deployment script to create the AKS cluster. This script wraps Terraform commands and configures your local `kubectl` context automatically.

```bash
# From the repository root
chmod +x deploy/scripts/deploy.sh

# Plan the deployment
./deploy/scripts/deploy.sh --provider azure --action plan --name my-sifnode-aks

# Apply the deployment
./deploy/scripts/deploy.sh --provider azure --action apply --name my-sifnode-aks
```

## Step 3: Deploy Sifnode via Helm

Once the cluster is ready and your context is set, deploy the Sifnode application:

```bash
# Update helm dependencies
helm dependency update deploy/helm/sifnode

# Install the chart using Azure-specific values
helm install sifnode deploy/helm/sifnode \
  --namespace sifchain \
  --create-namespace \
  -f deploy/helm/sifnode/values.yaml \
  -f deploy/helm/sifnode/values-azure.yaml
```

## Step 4: Verification

Check the status of your pods:

```bash
kubectl get pods -n sifchain
```

Check the external IP assigned to your node:

```bash
kubectl get svc -n sifchain
```

## Customization

You can modify the cluster size or region by editing `deploy/terraform/providers/azure/variables.tf` or passing variables via the CLI:

```bash
# Example: Deploying to West US with 5 nodes
terraform apply -var="location=West US" -var="node_count=5"
```

## Cleanup

To delete all resources created in Azure:

```bash
./deploy/scripts/deploy.sh --provider azure --action destroy --name my-sifnode-aks
