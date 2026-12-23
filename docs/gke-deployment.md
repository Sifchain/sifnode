# Running a Sifchain Validator on GKE

This guide walks through deploying a Sifchain node to [Google Kubernetes
Engine (GKE)](https://cloud.google.com/kubernetes-engine), mirroring the
existing AWS/EKS deployment setup. Infrastructure is provisioned with
Terraform, the node itself is deployed with the existing `sifnode` Helm
chart, and the whole lifecycle is driven through the existing `rake`
tasks with the new `gcp` provider.

## How it fits together

```
rake cluster:scaffold[testnet,gcp]     renders deploy/terraform/template/gcp/
                                       into .live/sifchain-gcp-testnet/
rake cluster:deploy[testnet,gcp]       terraform apply + gcloud kubeconfig
deploy/gke/deploy_gke.sh create ...    the two above, plus node deploy
rake cluster:sifnode:deploy:standalone[...gcp...]
                                       helm upgrade sifnode with values_gke.yaml
```

The GKE Terraform module lives in
[`deploy/terraform/providers/gcp`](../deploy/terraform/providers/gcp) and
mirrors the interface of the AWS module in `deploy/terraform/providers/aws`:

| AWS (EKS)                        | GCP (GKE)                                  |
|----------------------------------|--------------------------------------------|
| `module vpc` (terraform-aws)     | `google_compute_network` + subnetwork      |
| `module eks` node groups         | `google_container_cluster` + node pool     |
| EBS/EFS CSI drivers              | GCE PD via the default `standard` class    |
| IAM policy for volume ops        | default compute SA scopes                   |
| `write_kubeconfig` from EKS      | `gcloud container clusters get-credentials`|
| t2.medium / AL2 / 100GB          | e2-medium / pd-standard / 100GB            |

## Prerequisites

- A GCP project with billing enabled and the
  [Container, Compute Engine and Cloud Storage APIs](https://console.cloud.google.com/apis/library)
  enabled on it.
- [gcloud CLI](https://cloud.google.com/sdk/docs/install), authenticated:
  ```bash
  gcloud auth login
  gcloud auth application-default login
  ```
- `terraform` (>= 1.3), `helm` (v3), `kubectl`, `go` (used by the rake
  tasks to run `gotpl` for template rendering).
- Quota for the node pool (default: 1-3 × e2-medium in the chosen region).

## Quickstart

### 1. Provision the cluster

```bash
deploy/gke/deploy_gke.sh create testnet
```

This runs:

```bash
rake cluster:scaffold[testnet,gcp]   # renders the terraform config
rake cluster:deploy[testnet,gcp]     # terraform apply + kubeconfig fetch
```

The scaffolded config lands in `.live/sifchain-gcp-testnet/`; edit
`main.tf` there if you want a different region, machine type or capacity
(before applying).

### 2. Deploy the sifnode node

```bash
SIFNODE_MNEMONIC="<validator mnemonic>" \
deploy/gke/deploy_gke.sh deploy testnet
```

The chart is installed with `deploy/helm/sifnode/values_gke.yaml` layered on
top of `values.yaml`, which swaps persistence to the GCE PD `standard`
storage class and keeps the LoadBalancer service type.

### 3. Check it

```bash
deploy/gke/deploy_gke.sh status testnet
```

or directly:

```bash
export KUBECONFIG=.live/sifchain-gcp-testnet/kubeconfig_sifchain-gcp-testnet
kubectl -n sifnode get pods,svc,pvc
```

### Teardown

```bash
deploy/gke/deploy_gke.sh destroy testnet   # helm uninstall + terraform destroy
rm -rf .live/sifchain-gcp-testnet          # optional, drops the scaffolded config
```

## Using rake directly

The provider is just another argument — everything that takes
`[chainnet, provider]` now accepts `gcp` alongside `aws`:

```bash
rake cluster:scaffold[testnet,gcp]
rake cluster:deploy[testnet,gcp]
rake cluster:sifnode:deploy:standalone[testnet,gcp,sifnode,sifchain/sifnoded,testnet,my-node,"<mnemonic>"]
rake cluster:destroy[testnet,gcp]
```

The Helm tasks automatically pick up `values_gke.yaml` when the provider is
`gcp` (and no overlay is applied for providers that don't ship one).

## Configuration reference

Terraform variables (`deploy/terraform/providers/gcp/variables.tf`):

| Variable              | Default          | Notes                                        |
|-----------------------|------------------|----------------------------------------------|
| `project_id`          | gcloud default   | GCP project to deploy into                   |
| `region`              | —                | e.g. `us-central1` (set by the template)     |
| `cluster_name`        | —                | e.g. `sifchain-gcp-testnet`                  |
| `network_cidr`        | `10.0.0.0/16`    | Subnetwork range                             |
| `cluster_version`     | GKE default      | Pinned master version                        |
| `desired_capacity`    | `1`              | Node count when min == max                   |
| `min_capacity` / `max_capacity` | `1` / `3` | Autoscaling bounds when they differ     |
| `instance_type`       | `e2-medium`      | GCE machine type                             |
| `disk_type` / `disk_size` | `pd-standard` / `100` | Node boot disk                    |
| `deletion_protection` | `false`          | Cluster deletion protection                  |
| `labels`              | `{}`             | Cluster + node labels                        |

## Notes & differences from AWS

- **Kubeconfig** — GKE doesn't emit one through Terraform the way EKS does,
  so `rake cluster:deploy` fetches it with `gcloud container clusters
  get-credentials` into the same `.live/...` path the rake helpers expect.
- **Storage** — the node PVC (500Gi, ReadWriteOnce) binds to the GKE
  `standard` (pd-standard) class; the AWS-only EBS/EFS CSI driver variables
  have no GKE counterpart and are omitted.
- **Node permissions** — GKE nodes run under the default compute service
  account which already carries the required scopes. If your sifnode
  workloads need to call GCP APIs, prefer [Workload
  Identity](https://cloud.google.com/kubernetes-engine/docs/concepts/workload-identity)
  over node service account keys.
- **Cost** — a default cluster (3 × e2-medium + 500Gi pd-standard) runs
  roughly $180-220/month; scale `max_capacity` down for a testnet.

## Adapting for Azure AKS

The Azure sibling of this work (#503) slots into the same shape: a
`deploy/terraform/providers/az` module, a `terraform/template/az` directory
(one already exists for the old scaffolding flow) and a
`values_az.yaml` overlay — the rake CLI already reserves the provider
argument for it.