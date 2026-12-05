terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}
  # Replace with your own subscription ID only if you intentionally opt in to deploy.
  # Never commit real subscription IDs, credentials, or state files.
  subscription_id = var.subscription_id
}
