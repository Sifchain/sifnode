# GKE deployment

Single entry point for the Google Kubernetes Engine lifecycle:

```bash
./deploy_gke.sh <command> <chainnet>
```

| Command   | What it does                                                     |
|-----------|------------------------------------------------------------------|
| `create`  | scaffold terraform config, provision the cluster, fetch kubeconfig |
| `deploy`  | deploy the sifnode helm chart (with `values_gke.yaml`)           |
| `update`  | helm-upgrade the running sifnode release                         |
| `status`  | terraform outputs + nodes + sifnode workload                     |
| `destroy` | remove the release, then `terraform destroy`                     |

Everything is configurable through environment variables — see
`./deploy_gke.sh` usage. Full guide, prerequisites and configuration
reference: [docs/gke-deployment.md](../../docs/gke-deployment.md).