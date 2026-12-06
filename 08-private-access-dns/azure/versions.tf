terraform {
  required_version = ">= 1.6"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}

# The subscription ID comes from the ARM_SUBSCRIPTION_ID environment variable.
# storage_use_azuread makes the provider talk to storage with your login instead of account keys.
provider "azurerm" {
  features {}
  storage_use_azuread = true
}
