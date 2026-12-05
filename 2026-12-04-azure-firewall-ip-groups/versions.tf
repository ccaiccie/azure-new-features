terraform {
  required_version = ">= 1.6.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 4.0.0, < 6.0.0"
    }
  }
}

provider "azurerm" {
  features {}
  # Placeholder subscription ID for offline validation only.
  # Replace via ARM_SUBSCRIPTION_ID or terraform.tfvars only if you explicitly opt in.
  subscription_id = var.subscription_id
}
