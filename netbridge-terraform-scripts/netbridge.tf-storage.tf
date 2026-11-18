
# ### Azure Storage & Private LINK ###

# # Azure Storage
# resource "azurerm_storage_account" "storage" {
#     account_replication_type = "LRS"
#     account_tier = "Standard"
#     location = azurerm_resource_group.my_rg.location
#     name = "${local.my_tags.project}-${local.my_tags.usedBy}-mystore-${random}"
#     resource_group_name = azurerm_resource_group.my_rg.name
    
# }

