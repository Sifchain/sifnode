# sifnode

Sifchain is the omni-chain solution for DEXes. More performant, more robust crypto-economics for trading and security, more flexible trading capabilities, an extensible omni-chain roadmap and eventual true DAO governance.

Built using the Cosmos SDK and Tendermint, and generated with [Starport](https://github.com/tendermint/starport).

## Getting Started

To launch a validator or full-node on Sifchain, on either TestNet or BetaNet, then please see [here](https://github.com/Sifchain/sifchain-validators).

## Additional Resources

Feel free to ask questions on Discord [here](https://discord.gg/vdNRZBttC8).

# Sifnode Deployment

## Supported Providers

- [AWS EKS](docs/resources/tutorials/running-sifchain-validator-on-kubernetes.md)
- [Google Cloud GKE](docs/resources/gke-deployment.md)

## Deployment Scripts

- AWS: `deploy/terraform/providers/aws`
- GKE: `deploy/terraform/providers/gke`

## Helm Charts

- `deploy/helm/sifnode` (supports both AWS and GKE via `provider` field in `values.yaml`)
