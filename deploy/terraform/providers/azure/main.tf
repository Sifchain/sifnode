terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
  }
}

provider "azurerm" {
  features {}
}

resource "azurerm_resource_group" "sifnode" {
  name     = "${var.cluster_name}-rg"
  location = var.location
  tags     = var.tags
}
