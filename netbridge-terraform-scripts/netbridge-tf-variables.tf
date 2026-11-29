
locals {
  my_tags = {
    "project" = "netBridge"
    "usedBy"  = "tf"
  }

  my_locations = [
    "eastus",
    "westus",
    "eastasia",
    "centralus"
  ]

  my_storage_replication_type = [
    "LRS",                                ## Must be in LOWERCASES in order to be WORKED since declared lower() function in variable!!
    "GRS",
    "ZRS",
    "GZRS"
  ]

}

variable "rg_location" {
  type        = string
  description = "Enter the LOCATION of Resource Group"

  validation {
    condition = contains(local.my_locations, lower(replace(trimspace(var.rg_location), " ", "")))
    ### " east asia " --> Input will NOT BE TAKEN as valid AZURE LOCATION if 'replace()' function is not used to remove [" "] as depicted above 

    error_message = "Enter only these LOCATIONS from list"
  }
}


variable "storage_replication_type" {
  type = string
  description = "Enter the STORAGE REPLICATION Type"

  validation {
    condition = contains(local.my_storage_replication_type, upper(replace(trimspace(var.storage_replication_type), " ", "")))
    error_message = "Choose valid STORAGE REPLICATION Type"
  }
}


variable "account_tier" {
  type = string
  description = "Enter the STORAGE ACCOUNT_TIER"

  validation {
    error_message = "Choose valid STORAGE ACCOUNT_TIER"
    condition = contains(["Standard", "Premium"], var.account_tier)
  }
}


variable "vpn_location" {
  type        = string
  description = "Enter the LOCATION of Resource Group"

  validation {
    condition     = contains(local.my_locations, lower(replace(trimspace(var.vpn_location), " ", "")))
    error_message = "Enter only these LOCATIONS from list"
  }
}

variable "vpn_connections_key" {
  type        = string
  description = "Enter the SHARED KEY of S2S VPN Connections"
}



variable "vnet1-cidr" {
  type        = string
  description = "Enter the CIDR for VNET"
}

variable "vnet2-cidr" {
  type        = string
  description = "Enter the CIDR for VNET"
}

variable "gateway-cidr" {
  type        = string
  description = "Enter the CIDR for local Gateway"
}



variable "env_names" {
  type        = list(string)
  description = "Enter the environment names"
}



variable "win-username" {
  type        = string
  description = "Enter VM Username"
  validation {
    error_message = "Username must be LESS THAN 15 characters"
    condition     = length(var.win-username) <= 15
  }
}


variable "win-password" {
  type        = string
  description = "Enter VM Password"
  sensitive = true          ##  Protect your credentials:
}

variable "osDisk" {
  type        = number
  description = "Enter Disk Size"
  validation {
    condition     = var.osDisk >= 127
    error_message = "OS Disk size must be GREATER THAN or EQUAL to 127GB"
  }
}

variable "onprem_address_prefixes" {
  type = list(string)
  description = "Enter ONPREM address prefixes"
}
