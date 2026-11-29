
## Azure Route Table ##

# Route Table
resource "azurerm_route_table" "routeTable" {
  location            = azurerm_resource_group.my_rg.location
  name                = "${local.my_tags.project}-${local.my_tags.usedBy}-routeTable"
  resource_group_name = azurerm_resource_group.my_rg.name

  bgp_route_propagation_enabled = true

  depends_on = [ 
    azurerm_virtual_network_peering.workloadToVPN,
    azurerm_virtual_network_peering.vpnToWorkload
  ]


  tags = merge(local.my_tags, {
    "service" = "routeTable"
  })
}


# Custom Route for workloadToVPN
resource "azurerm_route" "onpremRoutes" {
    count = length(var.onprem_address_prefixes)

    address_prefix = var.onprem_address_prefixes[count.index]
    name = "onprem-${replace(var.onprem_address_prefixes[count.index], "/", "-")}"
    next_hop_type = "VirtualNetworkGateway"
    resource_group_name = azurerm_resource_group.my_rg.name
    route_table_name = azurerm_route_table.routeTable.name
}

# Associate Route Table with Each Workload Subnet
resource "azurerm_subnet_route_table_association" "routeTableAssociate" {
    count = length(var.env_names)
    
    route_table_id = azurerm_route_table.routeTable.id
    subnet_id = azurerm_subnet.subnet[count.index].id
}
