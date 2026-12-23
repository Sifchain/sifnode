# Deploying sifnode on Azure Kubernetes Service (AKS)

This guide mirrors the AWS EKS guide and uses the terraform stack in
`deploy/terraform/providers/az`.

## Prerequisites

- An Azure subscription.
- `az` CLI logged in (`az login`).
- Terraform >= 0.13.
- The sifnode helm chart from `deploy/helm/sifnode`.

## Create the cluster

From `deploy/terraform/providers/az`:

```bash
terraform init
terraform apply -var="resource_group=sifnode-rg" -var="cluster_name=sifnode"
terraform output -raw kubectl_config > kubeconfig
export KUBECONFIG=$PWD/kubeconfig
```

## Deploy sifnode

```bash
helm upgrade --install sifnode ../../helm/sifnode \
  --namespace sifnode --create-namespace \
  -f ../../helm/sifnode/values.yaml
```

## Scale and teardown

The default node pool autoscales between `min_capacity` and `max_capacity`
(see `variables.tf`). Tear down with `terraform destroy`.