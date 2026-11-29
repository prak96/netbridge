
## Azure VNET Peering ##

# (Peering) Workload VNet -> VPN VNet
resource "azurerm_virtual_network_peering" "workloadToVPN" {
    name = "workloadToVPN"
    remote_virtual_network_id = azurerm_virtual_network.my_vnet2.id
    resource_group_name = azurerm_resource_group.my_rg.name
    virtual_network_name = azurerm_virtual_network.my_vnet1.name
    
    allow_virtual_network_access = true
    allow_forwarded_traffic = true

    # Workload VNet uses the VPN VNet's existing gateway.
    # use_remote_gateways = true
}


# (Peering) VPN VNet -> Workload VNet
resource "azurerm_virtual_network_peering" "vpnToWorkload" {
    name = "vpnToWorkload"
    remote_virtual_network_id = azurerm_virtual_network.my_vnet1.id
    resource_group_name = azurerm_resource_group.my_rg.name
    virtual_network_name = azurerm_virtual_network.my_vnet2.name
    
    allow_virtual_network_access = true
    allow_forwarded_traffic = true

    # Allows the workload VNet to use the VPN gateway.
    # allow_gateway_transit = true
}
