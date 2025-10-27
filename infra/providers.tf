terraform {
  required_version = ">= 1.5.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.110"
    }
  }
  backend "azurerm" {}
}

provider "azurerm" {
  features {}
  # Uses Azure CLI login (AzureCLI@2 in pipeline)
  use_cli = true
}
