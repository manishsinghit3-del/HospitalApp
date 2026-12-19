terraform {
  backend "azurerm" {
    resource_group_name  = "rg-hospitalapp-tfstate"        # -> Resource group mein dalein
    storage_account_name = "sthospitalapptfstate2026"  # -> Storage account mein dalein
    container_name       = "tfstate"              # -> Container mein dalein
    key                  = "dev.terraform.tfstate"# -> Key mein dalein
  }


  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}
  subscription_id = "f9ea717d-4022-4b0d-9c45-d69b90047b46"
  tenant_id       = "ffc74251-b25b-416f-856c-395b1d2469e6"
}
