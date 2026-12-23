# Deploying sifnode on Google Kubernetes Engine (GKE)

This guide mirrors the AWS EKS guide and uses the terraform stack in
`deploy/terraform/providers/gcp`.

## Prerequisites

- A GCP project with billing enabled.
- `gcloud` CLI authenticated (`gcloud auth application-default login`).
- Terraform >= 0.13.
- The sifnode helm chart from `deploy/helm/sifnode`.

## Create the cluster

From `deploy/terraform/providers/gcp`:

```bash
terraform init
terraform apply -var="project=<YOUR_PROJECT>" -var="cluster_name=sifnode"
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

Node pool autoscales between `min_capacity` and `max_capacity`
(see `variables.tf`). Tear down with `terraform destroy`.