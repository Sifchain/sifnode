//
// Uncomment to manage state with Terraform Cloud
//

// terraform {
//    backend "remote" {
//        hostname = "app.terraform.io"
//        organization = ""
//
//        workspaces {
//            name = ""
//        }
//    }
// }

//
// Uncomment to manage state with Google Cloud Storage
//

// terraform {
//        backend "gcs" {
//        bucket = ""
//        prefix = ""
//    }
// }

// Sifchain terraform module
module sifchain {
    source                  = "../../deploy/terraform/providers/gcp"
    region                  = "us-central1"
    cluster_name            = "sifchain-gcp-{{.chainnet}}"
    labels = {
        Terraform           = true
        Project             = "sifchain"
        Chainnet            = "{{.chainnet}}"
    }
}