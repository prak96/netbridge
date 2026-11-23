terraform {
  required_version = "~>1.9.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~>5.0.0"
    }
    
    http = {
      source  = "hashicorp/http"
      version = "~> 3.4"
    }
  }
}

provider "azurerm" {
  features {}
}

resource "random_string" "resource_code" {
  length = 5
  special = false
  upper = false
}


# Resource Group
resource "azurerm_resource_group" "my_rg" {
  location = var.rg_location
  name     = "${local.my_tags.project}-${local.my_tags.usedBy}-statefile-rg"
  tags = merge(local.my_tags, {
    "service" = "resourceGroup"
  })
}


# Azure Storage for tfstate

## Storage ACCOUNT for tfstate
resource "azurerm_storage_account" "tfstate" {
  account_replication_type = var.storage_replication_type
  account_tier = var.account_tier
  location = var.rg_location
  name = "tfstatestore233${random_string.resource_code.result}"
  resource_group_name = azurerm_resource_group.my_rg.name
  tags = merge(local.my_tags, {
    "service" = "storageAccount"
  })
  
}

## Storage CONTAINER for tfstate
resource "azurerm_storage_container" "tfstate" {
  name = "tfstate"
  storage_account_id = azurerm_storage_account.tfstate.id
  container_access_type = "private"
}