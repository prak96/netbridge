
### Azure Storage & Private Endpoint with DNS ###

## Random IDs creation
resource "random_id" "myrandom" {
  byte_length = 4

}


# Azure Storage
resource "azurerm_storage_account" "storage" {
    account_replication_type = "LRS"
    account_tier = "Standard"
    account_kind = "StorageV2"

    location = azurerm_resource_group.my_rg.location
    name = "${lower(local.my_tags.project)}mystore${random_id.myrandom.hex}"
    resource_group_name = azurerm_resource_group.my_rg.name
    
    public_network_access_enabled = false

    allow_nested_items_to_be_public = false

    tags = merge(local.my_tags,{
        service = "privateStorage"
    })
}


# Dedicated Private Endpoint Subnet
resource "azurerm_subnet" "storagePrivateEndpointSubnet" {
    name = "${local.my_tags.project}-${local.my_tags.usedBy}-pe-subnet"
    resource_group_name = azurerm_resource_group.my_rg.name
    virtual_network_name = azurerm_virtual_network.my_vnet1.name

    private_endpoint_network_policies = "Disabled"

    address_prefixes = [
        cidrsubnet(var.vnet1-cidr, 11, 80)      ## To get Subnet CIDR as "x.x.10.0/27"
    ]
    
}


# Private DNS Zone for Blob Storage
resource "azurerm_private_dns_zone" "storageBlobDNS" {
    name = "privatelink.blob.core.windows.net"
    resource_group_name = azurerm_resource_group.my_rg.name

  tags = merge(local.my_tags,{
    service = "storagePrivateDNS"
  })
}


# Link Private DNS Zone with Workload VNet
resource "azurerm_private_dns_zone_virtual_network_link" "storageBlobDNSlink" {
    name = "${local.my_tags.project}-${local.my_tags.usedBy}-dns-link"
    private_dns_zone_id = azurerm_private_dns_zone.storageBlobDNS.id
    virtual_network_id = azurerm_virtual_network.my_vnet1.id
    
    registration_enabled = false
    
}



# Storage Private Endpoint
resource "azurerm_private_endpoint" "storageBlobPE" {
    location = azurerm_resource_group.my_rg.location
    name = "${local.my_tags.project}-${local.my_tags.usedBy}-blob-pe"
    resource_group_name = azurerm_resource_group.my_rg.name
    
    subnet_id = azurerm_subnet.storagePrivateEndpointSubnet.id

    private_service_connection {
        is_manual_connection = false
        name = "${local.my_tags.project}-blob-connection"
        private_connection_resource_id = azurerm_storage_account.storage.id

        subresource_names = [
            "blob"
        ]
    }

  private_dns_zone_group {
    name = "${local.my_tags.project}-storage-dns-zone-group"
    private_dns_zone_ids = [
        azurerm_private_dns_zone.storageBlobDNS.id
    ]
  }


  tags = merge(local.my_tags, {
    service = "storagePrivateEndpoint"
  })

  depends_on = [ 
    azurerm_private_dns_zone_virtual_network_link.storageBlobDNSlink
   ]
}











