# GKE does not have terraform write a kubeconfig for us; after
# rake cluster:deploy fetch one with:
#   gcloud container clusters get-credentials sifchain-gcp-{{.chainnet}} \
#     --region us-central1 \
#     --kubeconfig $(pwd)/kubeconfig_sifchain-gcp-{{.chainnet}}
export KUBECONFIG=$(pwd)/kubeconfig_sifchain-gcp-{{.chainnet}}